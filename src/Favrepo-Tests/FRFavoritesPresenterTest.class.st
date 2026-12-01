"
I test the favorites window without opening it, except to check that only one window opens.
"
Class {
	#name : 'FRFavoritesPresenterTest',
	#superclass : 'FRSpecTestCase',
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> addDevGroup [
	"Favrepo is cloned, Seaside is not cloned, Ghost is no favorite."

	application groupStore add: (FRGroup name: 'Dev' members: #( 'Favrepo' 'Seaside' 'Ghost' )).
	presenter refresh
]

{ #category : 'helpers' }
FRFavoritesPresenterTest >> clickBottomBranchOf: aName [

	presenter selectFavoriteNamed: aName.
	(self menuItemNamed: 'Define bottom branch') execute
]

{ #category : 'helpers' }
FRFavoritesPresenterTest >> clickCloneOf: aName [

	((presenter rowNamed: aName) presenters detect: [ :each |
		 (each isKindOf: SpButtonPresenter) and: [ each help = 'Clone it with Iceberg' ] ]) click
]

{ #category : 'helpers' }
FRFavoritesPresenterTest >> clickLoadOf: aName [

	((presenter rowNamed: aName) presenters detect: [ :each |
		 (each isKindOf: SpButtonPresenter) and: [ each label = 'Load' ] ]) click
]

{ #category : 'helpers' }
FRFavoritesPresenterTest >> doubleClick: aName [

	| browsed |
	browsed := OrderedCollection new.
	application repositoryBrowser: [ :repository | browsed add: repository ].
	presenter favoritesList contentView doActivateAtIndex: (presenter rows indexOf: (presenter rowNamed: aName)).
	^ browsed asArray
]

{ #category : 'helpers' }
FRFavoritesPresenterTest >> menuItemNamed: aString [

	^ presenter favoritesList actions allCommands detect: [ :each | each name = aString ]
]

{ #category : 'helpers' }
FRFavoritesPresenterTest >> pick: aBranch in: aName [

	((presenter rowNamed: aName) presenters detect: [ :each | each isKindOf: SpDropListPresenter ])
		selectItem: aBranch
]

{ #category : 'running' }
FRFavoritesPresenterTest >> setUp [

	super setUp.
	presenter := application instantiate: FRFavoritesPresenter
]

{ #category : 'helpers' }
FRFavoritesPresenterTest >> shownNames [

	^ presenter rows collect: [ :each | each favorite name ] as: Array
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testAddedFavoriteHiddenByTheFilterIsShown [

	| favorite |
	presenter filterInput text: 'side'.
	favorite := FRFavorite url: 'git@github.com:FedeLoch/Ume.git'.
	store add: favorite.
	presenter favoriteAccepted: favorite.
	self assert: presenter filterInput text isEmpty.
	self assert: presenter selectedFavorite name equals: 'Ume'
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testAddedFavoriteMatchingTheFilterKeepsIt [

	| favorite |
	presenter filterInput text: 'sea'.
	favorite := FRFavorite url: 'git@github.com:pharo/Research.git'.
	store add: favorite.
	presenter favoriteAccepted: favorite.
	self assert: presenter filterInput text equals: 'sea'.
	self assert: self shownNames equals: #( 'Research' 'Seaside' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testBottomBranchComesRightAfterRemoveInTheMenu [

	| names |
	names := presenter favoritesList actions allCommands collect: [ :each | each name ] as: Array.
	self assert: (names indexOf: 'Define bottom branch') equals: (names indexOf: 'Remove from favorites') + 1
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testBottomBranchNeedsAClone [

	presenter selectFavoriteNamed: 'Favrepo'.
	self assert: (self menuItemNamed: 'Define bottom branch') canBeExecuted.
	presenter selectFavoriteNamed: 'Roassal'.
	self deny: (self menuItemNamed: 'Define bottom branch') canBeExecuted.
	presenter selectFavoriteNamed: 'Seaside'.
	self deny: (self menuItemNamed: 'Define bottom branch') canBeExecuted
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testBottomBranchOfAGroupOnlyUsesClonedMembers [

	self addDevGroup.
	self clickBottomBranchOf: 'Dev'.
	self assert: (loader bottomBranched collect: [ :each | each name ] as: Array) equals: #( 'Favrepo' ).
	self assert: (application lastReport includesSubstring: 'Seaside: no clone')
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testBranchChoicesKeepTheFavoriteBranch [

	| row |
	row := presenter rowNamed: 'Seaside'.
	self assert: row branchChoices equals: #( 'master' ).
	self assert: row selectedBranch equals: 'master'
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testBranchChoicesOfAClone [

	| row |
	row := presenter rowNamed: 'Favrepo'.
	self assert: row branchChoices equals: #( 'master' 'dev' 'Other…' ).
	self assert: row selectedBranch equals: 'master'
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testBranchPickedInABuiltWindowIsSaved [

	presenter build.
	self pick: 'dev' in: 'Favrepo'.
	self assert: (store favoriteNamed: 'Favrepo' ifNone: [ nil ]) branch equals: 'dev'
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testBuildingRowsLeavesTheSharedFontsRegular [

	| regular |
	regular := { 10. 14 } collect: [ :size |
		           LogicalFont
			           familyName: StandardFonts defaultFont familyName
			           pointSize: size ].
	presenter build.
	self
		assert: (regular collect: [ :each | each weightValue ])
		equals: #( 400 400 )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testChangeBranchIsSaved [

	presenter changeBranch: 'dev' of: (presenter rowNamed: 'Favrepo') favorite.
	self assert: (store favoriteNamed: 'Favrepo' ifNone: [ nil ]) branch equals: 'dev'.
	self assert: (presenter rowNamed: 'Favrepo') selectedBranch equals: 'dev'
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testClearedFilterShowsAllTheRows [

	presenter filterInput text: 'side'.
	presenter filterInput text: ''.
	self assert: self shownNames equals: #( 'Favrepo' 'Roassal' 'Seaside' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testCloneButtonOfABuiltWindowOnlyClones [

	presenter build.
	self clickCloneOf: 'Seaside'.
	self assert: (loader cloned collect: [ :each | each name ] as: Array) equals: #( 'Seaside' ).
	self assert: loader loaded isEmpty
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testCloneGroupOnlyClonesMembersWithoutClone [

	self addDevGroup.
	presenter cloneGroup: (presenter rowNamed: 'Dev') group.
	self assert: (loader cloned collect: [ :each | each name ] as: Array) equals: #( 'Seaside' ).
	self assert: (application lastReport includesSubstring: 'Favrepo: already cloned').
	self assert: (application lastReport includesSubstring: 'Ghost: not a favorite')
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testCloneOfALoadedRowWithoutClone [

	self clickCloneOf: 'Roassal'.
	self assert: (loader cloned collect: [ :each | each name ] as: Array) equals: #( 'Roassal' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testClonedRowIsGreyAndCanBeLoaded [

	| row |
	row := presenter rowNamed: 'Favrepo'.
	self assert: row isGrey.
	self deny: row isCloneEnabled.
	self assert: row isLoadEnabled.
	self assert: row isBranchEditable.
	self deny: row showsCheck.
	self assert: row stateDescription equals: 'Cloned, not loaded'
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testCreateBranchInMembersCancelledDoesNothing [

	self addDevGroup.
	application requestAnswer: nil.
	presenter createBranchInMembersOf: (presenter rowNamed: 'Dev') group.
	self assert: loader branched isEmpty
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testCreateBranchInMembersIsOnlyForGroups [

	self addDevGroup.
	presenter selectFavoriteNamed: 'Favrepo'.
	self deny: presenter canCreateBranchInMembersOfSelection.
	presenter selectFavoriteNamed: 'Dev'.
	self assert: presenter canCreateBranchInMembersOfSelection
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testCreateBranchInMembersOnlyUsesClonedMembers [

	self addDevGroup.
	application requestAnswer: ' feature-x '.
	presenter selectFavoriteNamed: 'Dev'.
	(self menuItemNamed: 'Create branch in every member…') execute.
	self assert: loader branched asArray equals: { ('Favrepo' -> 'feature-x') }.
	self assert: (application lastReport includesSubstring: 'Seaside: no clone').
	self assert: (application lastReport includesSubstring: 'Ghost: not a favorite')
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testCreateBranchInMembersReportsFailures [

	self addDevGroup.
	loader failWith: 'Favrepo already has a branch feature-x'.
	presenter createBranch: 'feature-x' inMembersOf: (presenter rowNamed: 'Dev') group.
	self assert: (application lastFailure includesSubstring: 'already has a branch feature-x')
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testCreatePharoIntegrationNeedsAClonedExternalProject [
	"Microdown is a Pharo external project and is cloned; Favrepo is cloned but no external project; Roassal is an external project without clone."

	| item |
	store add: (FRFavorite url: 'git@github.com:pillar-markup/Microdown.git').
	presenter refresh.
	item := self menuItemNamed: 'Create Pharo integration branch…'.
	presenter selectFavoriteNamed: 'Microdown'.
	self assert: item canBeExecuted.
	presenter selectFavoriteNamed: 'Favrepo'.
	self deny: item canBeExecuted.
	presenter selectFavoriteNamed: 'Roassal'.
	self deny: item canBeExecuted
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testDefineBottomBranchOfAClone [

	self clickBottomBranchOf: 'Favrepo'.
	self assert: (loader bottomBranched collect: [ :each | each name ] as: Array) equals: #( 'Favrepo' ).
	self assert: (application lastMessage includesSubstring: 'Favrepo')
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testDoubleClickOnAGroupOpensNothing [

	self addDevGroup.
	presenter browseFavorite: (presenter rowNamed: 'Dev') group
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testDoubleClickOnANotClonedFavoriteOpensNothing [

	self assert: (self doubleClick: 'Seaside') isEmpty
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testDoubleClickOpensTheIcebergRepository [

	self assert: (self doubleClick: 'Favrepo') equals: #( #favrepoRepository )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testEveryRowShowsTheSameControls [

	| shapes |
	shapes := presenter rows collect: [ :row | row layout children collect: [ :each | each class ] as: Array ].
	self assert: shapes asSet size equals: 1.
	self assert: ((presenter rowNamed: 'Roassal') layout children count: [ :each | each isKindOf: SpButtonPresenter ]) equals: 2
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterDropsTheSelectionOfAHiddenRow [
	"Favrepo is the first row, and Seaside becomes the first one: it must not become the selected one."

	presenter selectFavoriteNamed: 'Favrepo'.
	presenter filterInput text: 'sea'.
	self assert: presenter selectedFavorite isNil
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterDropsTheSelectionOfAHiddenRowInABuiltWindow [

	presenter build.
	presenter selectFavoriteNamed: 'Favrepo'.
	presenter filterInput text: 'sea'.
	self assert: presenter selectedFavorite isNil
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterIgnoresCase [

	presenter filterInput text: 'SEA'.
	self assert: self shownNames equals: #( 'Seaside' )
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterIgnoresSurroundingSpaces [

	presenter filterInput text: ' sea '.
	self assert: self shownNames equals: #( 'Seaside' )
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterIsAtTheBottom [

	self assert: presenter layout children last identicalTo: presenter filterInput
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterKeepsTheRowPresenters [
	"Typing only chooses which rows are shown: the image is not looked at again."

	| row |
	row := presenter rowNamed: 'Seaside'.
	presenter filterInput text: 'sea'.
	self assert: (presenter rowNamed: 'Seaside') identicalTo: row
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterKeepsTheRowsWhoseNameContainsTheText [

	presenter filterInput text: 'side'.
	self assert: self shownNames equals: #( 'Seaside' )
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterKeepsTheSelectionOfAShownRow [

	presenter selectFavoriteNamed: 'Seaside'.
	presenter filterInput text: 'sea'.
	self assert: presenter selectedFavorite name equals: 'Seaside'
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterKeepsTheSelectionOfAShownRowInABuiltWindow [

	presenter build.
	presenter selectFavoriteNamed: 'Seaside'.
	presenter filterInput text: 'sea'.
	self assert: presenter selectedFavorite name equals: 'Seaside'
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterLooksAtTheNameOnly [
	"Seaside is in the project SeasideSt/Seaside: the owner is not the name."

	presenter filterInput text: 'SeasideSt'.
	self assert: self shownNames isEmpty
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterOfABuiltWindow [

	presenter build.
	presenter filterInput text: 'side'.
	self assert: self shownNames equals: #( 'Seaside' ).
	presenter filterInput text: ''.
	self assert: self shownNames equals: #( 'Favrepo' 'Roassal' 'Seaside' )
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testFilterShowsGroupsHavingAMatchingMember [

	self addDevGroup.
	presenter filterInput text: 'seaside'.
	self assert: self shownNames equals: #( 'Dev' 'Seaside' )
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testFilterStaysAppliedAfterRefresh [

	presenter filterInput text: 'side'.
	store add: (FRFavorite url: 'git@github.com:FedeLoch/Ume.git').
	presenter refresh.
	self assert: self shownNames equals: #( 'Seaside' )
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testGroupBranchSummary [

	self addDevGroup.
	self assert: (presenter rowNamed: 'Dev') branchText equals: '2 on master'
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testGroupOfLoadedMembersShowsCheck [

	| row |
	application groupStore add: (FRGroup name: 'Done' members: #( 'Roassal' )).
	presenter refresh.
	row := presenter rowNamed: 'Done'.
	self assert: row showsCheck.
	self deny: row isGrey
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testGroupRowShowsMembersAndTheirState [

	| row |
	self addDevGroup.
	row := presenter rowNamed: 'Dev'.
	self assert: row nameText equals: 'Dev'.
	self assert: row pathText equals: 'Favrepo · Seaside · Ghost?'.
	self assert: row stateDescription equals: '2 members · 1 cloned · 0 loaded · 1 missing'.
	self assert: row isGrey.
	self deny: row showsCheck
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testGroupsComeFirst [

	self addDevGroup.
	self assert: self shownNames first equals: 'Dev'.
	self assert: (presenter rowNamed: 'Dev') class equals: FRGroupRowPresenter
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testHelpButtonShowsTheHelp [

	(presenter presenters detect: [ :each |
		 (each isKindOf: SpButtonPresenter) and: [ each help = 'What Favorite repositories can do' ] ]) click.
	self assert: application lastHelp equals: FRFavoritesPresenter helpText
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testHelpDescribesEveryRowMenuItem [

	| help |
	help := FRFavoritesPresenter helpText.
	presenter favoritesList actions allCommands do: [ :each |
		self assert: (help includesSubstring: each name) description: [ '{1} is not in the help' format: { each name } ] ]
]

{ #category : 'tests - filter' }
FRFavoritesPresenterTest >> testHelpDescribesTheFilter [

	self assert: (FRFavoritesPresenter helpText includesSubstring: presenter filterInput placeholder)
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testHelpIsMicrodown [

	self assert: (Microdown parse: FRFavoritesPresenter helpText) children first level equals: 1
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testIcebergButtonOpensIceberg [

	| opened |
	opened := false.
	application icebergOpener: [ opened := true ].
	presenter icebergButton click.
	self assert: opened
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoadButtonLoadsTheBranchPickedInTheDropList [

	self pick: 'dev' in: 'Favrepo'.
	self clickLoadOf: 'Favrepo'.
	self assert: (loader loaded collect: [ :each | each branch ] as: Array) equals: #( 'dev' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoadButtonOfABuiltWindowLoads [

	presenter build.
	self clickLoadOf: 'Favrepo'.
	self assert: (loader loaded collect: [ :each | each name ] as: Array) equals: #( 'Favrepo' )
]

{ #category : 'tests - errors' }
FRFavoritesPresenterTest >> testLoadFailureKeepsTheRowGreyAndIsReported [

	loader failWith: 'no baseline'.
	presenter loadFavorite: (presenter rowNamed: 'Favrepo') favorite.
	self assert: (presenter rowNamed: 'Favrepo') isGrey.
	self assert: (presenter rowNamed: 'Favrepo') isLoadEnabled.
	self assert: application lastFailure equals: 'no baseline'
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testLoadGroupGoesOnAfterAFailureAndReportsIt [

	self addDevGroup.
	loader failWith: 'no baseline'.
	presenter loadGroup: (presenter rowNamed: 'Dev') group.
	self assert: (application lastFailure includesSubstring: 'Favrepo: no baseline').
	self assert: (application lastFailure includesSubstring: 'Seaside: no baseline')
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testLoadGroupLoadsTheMembersInOrder [

	self addDevGroup.
	presenter loadGroup: (presenter rowNamed: 'Dev') group.
	self assert: (loader loaded collect: [ :each | each name ] as: Array) equals: #( 'Favrepo' 'Seaside' ).
	self assert: (application lastReport includesSubstring: 'Done: Favrepo, Seaside')
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoadUsesTheLoader [

	presenter loadFavorite: (presenter rowNamed: 'Seaside') favorite.
	self assert: (loader loaded collect: [ :each | each name ] as: Array) equals: #( 'Seaside' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoadedRowIsNotGreyAndShowsCheck [

	| row |
	store add: (FRFavorite url: 'git@github.com:pillar-markup/Microdown.git').
	presenter refresh.
	row := presenter rowNamed: 'Microdown'.
	self deny: row isGrey.
	self deny: row isCloneEnabled.
	self deny: row isLoadEnabled.
	self assert: row showsCheck
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoadedRowShowsCheckedOutBranchAndCannotChangeIt [

	| row |
	store add: (FRFavorite url: 'git@github.com:pillar-markup/Microdown.git' name: 'Microdown' branch: 'dev').
	presenter refresh.
	row := presenter rowNamed: 'Microdown'.
	self assert: row selectedBranch equals: 'v2.9.3'.
	self deny: row isBranchEditable
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoadedRowWithoutCloneOffersClone [
	"Roassal came with the image: loaded, but cloning it is how one starts working on it."

	| row |
	row := presenter rowNamed: 'Roassal'.
	self deny: row isGrey.
	self assert: row showsCheck.
	self assert: row isCloneEnabled.
	self deny: row isLoadEnabled
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoaderReportsAttachingThroughTheApplication [
	"What the loader tells after attaching a clone to the code of the image reaches the user."

	application newLoader report: 'Spec2 attached'.
	self assert: application lastReport equals: 'Spec2 attached'
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testMostClonedFavoritesComeFirst [

	| favorites |
	favorites := {
		             (FRFavorite url: 'https://github.com/a/One' name: 'One' branch: nil).
		             ((FRFavorite url: 'https://github.com/a/Two' name: 'Two' branch: nil) withCloneCount: 5).
		             (FRFavorite url: 'https://github.com/a/Three' name: 'Three' branch: nil).
		             ((FRFavorite url: 'https://github.com/a/Four' name: 'Four' branch: nil) withCloneCount: 2) }.
	
	self assert: ((FRFavoritesPresenter basicNew sortedByCloneCount: favorites) collect: #name) equals: #( 'Two' 'Four' 'One' 'Three' )
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testNoPharoIntegrationForAGroup [

	self addDevGroup.
	presenter selectFavoriteNamed: 'Dev'.
	self deny: presenter canCreatePharoIntegrationOfSelection
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testNotClonedRowIsGreyAndCanOnlyBeCloned [

	| row |
	row := presenter rowNamed: 'Seaside'.
	self assert: row isGrey.
	self assert: row isCloneEnabled.
	self deny: row isLoadEnabled.
	self deny: row isBranchEditable.
	self deny: row showsCheck.
	self assert: row stateDescription equals: 'Not cloned'
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testOpenPharoIntegrationPRNeedsTheIntegrationBranch [
	"The Microdown of the fixture has no clone repository to read the branch from, so there is no integration branch."

	store add: (FRFavorite url: 'git@github.com:pillar-markup/Microdown.git').
	presenter refresh.
	presenter selectFavoriteNamed: 'Microdown'.
	self deny: (self menuItemNamed: 'Open Pharo integration PR') canBeExecuted
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testPharoIntegrationItemsComeAfterDefineBottomBranch [

	| names start |
	names := presenter favoritesList actions allCommands collect: [ :each | each name ] as: Array.
	start := names indexOf: 'Define bottom branch'.
	self
		assert: (names copyFrom: start to: start + 2)
		equals: #( 'Define bottom branch' 'Create Pharo integration branch…' 'Open Pharo integration PR' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRefreshButtonTakesBranchesFromIceberg [

	presenter refreshButton click.
	self assert: (store favoriteNamed: 'Favrepo' ifNone: [ nil ]) branch equals: 'master'.
	self assert: (presenter rowNamed: 'Favrepo') selectedBranch equals: 'master'
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRefreshReadsTheStoreAgain [

	store add: (FRFavorite url: 'git@github.com:FedeLoch/Ume.git').
	presenter refresh.
	self assert: (presenter rows collect: [ :each | each favorite name ] as: Array) equals: #( 'Favrepo' 'Roassal' 'Seaside'
	   'Ume' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRemoveFavorite [

	presenter removeFavorite: (presenter rowNamed: 'Seaside') favorite.
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' ).
	self assert: (presenter rows collect: [ :each | each favorite name ] as: Array) equals: #( 'Favrepo' 'Roassal' )
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testRemoveFavoriteInNoGroupDoesNotAsk [

	presenter removeFavorite: (presenter rowNamed: 'Seaside') favorite.
	self assert: application lastQuestion isNil
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testRemoveFavoriteOfAGroupAsksAndLeavesTheGroup [

	self addDevGroup.
	presenter removeFavorite: (presenter rowNamed: 'Seaside') favorite.
	self assert: (application lastQuestion includesSubstring: 'Dev').
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' ).
	self assert: (application groupStore groupNamed: 'Dev' ifNone: [ nil ]) memberNames equals: #( 'Favrepo' 'Ghost' )
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testRemoveFavoriteOfAGroupCanBeCancelled [

	self addDevGroup.
	application confirmAnswer: false.
	presenter removeFavorite: (presenter rowNamed: 'Seaside') favorite.
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' 'Seaside' ).
	self assert: (application groupStore groupNamed: 'Dev' ifNone: [ nil ]) memberNames equals: #( 'Favrepo' 'Seaside' 'Ghost' )
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testRemoveGroupKeepsItsFavorites [

	self addDevGroup.
	presenter removeFavorite: (presenter rowNamed: 'Dev') group.
	self assert: application groupStore groups isEmpty.
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' 'Seaside' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRemoveSelectedFavorite [

	presenter selectFavoriteNamed: 'Seaside'.
	presenter removeSelectedFavorite.
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRowNameIsBold [

	| row nameLabel |
	row := presenter rowNamed: 'Seaside'.
	nameLabel := row presenters detect: [ :each |
		             (each isKindOf: SpLabelPresenter) and: [
			             each label = 'Seaside' ] ].
	self assert: (nameLabel displayBold value: nameLabel label)
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRowShowsNameAndProjectPath [

	| row |
	row := presenter rowNamed: 'Seaside'.
	self assert: row nameText equals: 'Seaside'.
	self assert: row pathText equals: 'SeasideSt/Seaside'
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRowsFollowTheStoreSortedByName [

	self assert: (presenter rows collect: [ :each | each favorite name ] as: Array) equals: #( 'Favrepo' 'Roassal' 'Seaside' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRowsOfABuiltWindowGetTheirOwnHeight [
	"Rows have two lines: the table must use the height each row asks for, not its default row height."

	| table |
	presenter build.
	table := presenter favoritesList contentView adapter widget.
	self assert: presenter rows isNotEmpty.
	1 to: presenter rows size do: [ :index |
	self assert: (table container rowHeight: index default: table rowHeight) equals: (table dataSource rowHeight: index) ]
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRunOpensOnlyOneWindow [

	application run.
	application run.
	self assert: application windows size equals: 1
]

{ #category : 'tests - save' }
FRFavoritesPresenterTest >> testSaveButtonWritesTheFavoritesToTheFile [

	store file delete.
	presenter saveButton click.
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' 'Seaside' )
]

{ #category : 'tests - save' }
FRFavoritesPresenterTest >> testSaveKeepsTheFavoritesHiddenByTheFilter [

	presenter filterInput text: 'side'.
	store file delete.
	presenter saveButton click.
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' 'Seaside' )
]

{ #category : 'tests - save' }
FRFavoritesPresenterTest >> testSaveTellsWhereTheFavoritesWent [

	presenter saveButton click.
	self assert: (application lastMessage includesSubstring: store file fullName)
]

{ #category : 'tests - groups' }
FRFavoritesPresenterTest >> testSaveWritesOnlyFavoritesNotGroups [

	self addDevGroup.
	presenter saveFavorites.
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' 'Seaside' ).
	self assert: (application groupStore groups collect: [ :each | each name ]) equals: #( 'Dev' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testSelectFavoriteNamed [

	presenter selectFavoriteNamed: 'seaside'.
	self assert: presenter selectedFavorite name equals: 'Seaside'
]

{ #category : 'tests - update' }
FRFavoritesPresenterTest >> testUpdateButtonReopensTheWindowAfterAnUpdate [
	| updater |
	updater := FRRecordingSelfUpdater new answer: 'Favrepo was updated' updated: true; yourself.
	application selfUpdater: updater.
	presenter open.
	presenter updateButton click.
	self assert: application windows size equals: 1.
	self deny: application windows anyOne presenter == presenter
]

{ #category : 'tests - update' }
FRFavoritesPresenterTest >> testUpdateButtonReportsAFailure [
	| updater |
	updater := FRRecordingSelfUpdater new failWith: (FRError new messageText: 'no network'); yourself.
	application selfUpdater: updater.
	presenter updateButton click.
	self assert: (application lastFailure includesSubstring: 'no network').
	self assert: application lastReport isNil
]

{ #category : 'tests - update' }
FRFavoritesPresenterTest >> testUpdateButtonReportsWhatTheUpdaterDid [
	| updater |
	updater := FRRecordingSelfUpdater new answer: 'Favrepo is up to date' updated: false; yourself.
	application selfUpdater: updater.
	presenter updateButton click.
	self assert: updater updates equals: 1.
	self assert: application lastReport equals: 'Favrepo is up to date'
]
