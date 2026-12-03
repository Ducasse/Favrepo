"
I show a group of favorites as one row of the favorites window, laid out like a favorite row so the list reads the same: the group name with a folder icon, its member names instead of a project path, Clone, a summary of the members' branches instead of the branch list, Load and the loaded check mark.

My state combines the states of my members: the check mark when they are all loaded, grey when none is cloned. Clone only clones the members without a clone, and members missing from the favorites are shown with a question mark and skipped.
"
Class {
	#name : 'FRGroupRowPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'group',
		'members',
		'missingNames',
		'states',
		'branches',
		'isLoading',
		'favoritesPresenter',
		'nameLabel',
		'pathLabel',
		'cloneButton',
		'branchLabel',
		'loadButton',
		'loadedLabel',
		'folderImage'
	],
	#category : 'Favrepo-Spec',
	#package : 'Favrepo-Spec'
}

{ #category : 'accessing' }
FRGroupRowPresenter >> backgroundStyle [
	"The style giving my row its shade of blue, after what my members still need most: frToClone when one has no clone, frToLoad when one still has to be loaded, frLoaded otherwise."

	self membersToClone ifNotEmpty: [ ^ 'frToClone' ].
	(self membersInState: #( #cloned )) ifNotEmpty: [ ^ 'frToLoad' ].
	^ 'frLoaded'
]

{ #category : 'updating' }
FRGroupRowPresenter >> beCloning [

	cloneButton
		help: 'Cloning…';
		disable
]

{ #category : 'updating' }
FRGroupRowPresenter >> beLoading [

	isLoading := true.
	loadButton
		label: 'Loading';
		disable
]

{ #category : 'accessing' }
FRGroupRowPresenter >> branchSummary [
	"How many members are on each branch, the most common first: 3 on main, 1 on dev."

	| counts |
	counts := branches asBag sortedCounts collect: [ :each |
		          '{1} on {2}' format: {
			          each key.
			          each value } ].
	^ ', ' join: counts
]

{ #category : 'accessing' }
FRGroupRowPresenter >> branchText [

	^ branchLabel label
]

{ #category : 'accessing' }
FRGroupRowPresenter >> cloneHelp [

	^ self isCloneEnabled
		  ifTrue: [ 'Clone the members without a clone: ' , (', ' join: (self membersToClone collect: [ :each | each name ])) ]
		  ifFalse: [ 'Every member is cloned' ]
]

{ #category : 'state' }
FRGroupRowPresenter >> clonedMembers [

	^ self membersInState: #( #cloned #loaded )
]

{ #category : 'layout' }
FRGroupRowPresenter >> defaultLayout [
	"The layout of a favorite row, with the branch summary in place of the branch list."

	^ SpBoxLayout newLeftToRight
		  spacing: 8;
		  vAlignCenter;
		  add: folderImage width: 16;
		  add: (SpBoxLayout newTopToBottom
			   add: nameLabel expand: false;
			   add: pathLabel expand: false;
			   yourself);
		  add: cloneButton withConstraints: [ :constraints |
			  constraints
				  width: 30;
				  height: 26 ];
		  add: branchLabel withConstraints: [ :constraints |
			  constraints
				  width: 130;
				  height: 26 ];
		  add: loadButton withConstraints: [ :constraints |
			  constraints
				  width: 60;
				  height: 26 ];
		  add: loadedLabel width: 16;
		  yourself
]

{ #category : 'accessing' }
FRGroupRowPresenter >> favorite [
	"What my row stands for in the list: my group. The window asks it #isGroup to act on a group instead of a favorite."

	^ group
]

{ #category : 'accessing' }
FRGroupRowPresenter >> favoritesPresenter: aFavoritesPresenter [
	"The main window that clones and loads for me. Not my owner: the component list re-parents its rows when it is built."

	favoritesPresenter := aFavoritesPresenter
]

{ #category : 'accessing' }
FRGroupRowPresenter >> group [

	^ group
]

{ #category : 'initialization' }
FRGroupRowPresenter >> initialize [

	super initialize.
	isLoading := false.
	members := #(  ).
	missingNames := #(  ).
	states := #(  ).
	branches := #(  )
]

{ #category : 'initialization' }
FRGroupRowPresenter >> initializePresenters [
	"Bold through the text, not a Font style: SpFontStyle makes shared fonts bold."

	nameLabel := self newLabel
		             displayBold: [ :text | true ];
		             yourself.
	pathLabel := self newLabel.
	folderImage := self newImage
		               image: (self iconNamed: #folder);
		               yourself.
	cloneButton := self newButton
		               icon: (self iconNamed: #down);
		               action: [ favoritesPresenter cloneGroup: group ];
		               yourself.
	branchLabel := self newLabel.
	loadButton := self newButton
		              label: 'Load';
		              action: [ favoritesPresenter loadGroup: group ];
		              yourself.
	loadedLabel := self newLabel
]

{ #category : 'testing' }
FRGroupRowPresenter >> isBottomBranchEnabled [

	^ self clonedMembers isNotEmpty
]

{ #category : 'testing' }
FRGroupRowPresenter >> isCloneEnabled [

	^ self membersToClone isNotEmpty
]

{ #category : 'testing' }
FRGroupRowPresenter >> isGrey [
	"None of my members is loaded, as a favorite row is grey when nothing of it is loaded."

	^ self loadedMembers isEmpty
]

{ #category : 'testing' }
FRGroupRowPresenter >> isLoadEnabled [

	^ members isNotEmpty
]

{ #category : 'testing' }
FRGroupRowPresenter >> isLoaded [
	"All my members are loaded."

	^ members isNotEmpty and: [ self loadedMembers size = members size ]
]

{ #category : 'testing' }
FRGroupRowPresenter >> isLoading [

	^ isLoading
]

{ #category : 'accessing' }
FRGroupRowPresenter >> loadHelp [

	^ self isLoadEnabled
		  ifTrue: [ 'Clone if needed and load every member, in order' ]
		  ifFalse: [ 'No member is a favorite' ]
]

{ #category : 'state' }
FRGroupRowPresenter >> loadedMembers [

	^ self membersInState: #( #loaded #loadedWithoutClone )
]

{ #category : 'testing' }
FRGroupRowPresenter >> matches: aPattern [
	"Whether the filter shows me: my name or the name of a member contains aPattern, ignoring case."

	^ (group name includesSubstring: aPattern caseSensitive: false) or: [
		  group memberNames anySatisfy: [ :each | each includesSubstring: aPattern caseSensitive: false ] ]
]

{ #category : 'accessing' }
FRGroupRowPresenter >> memberText [
	"My member names in order, the missing ones followed by a question mark."

	^ ' · ' join: (group memberNames collect: [ :each |
		   (missingNames includes: each)
			   ifTrue: [ each , '?' ]
			   ifFalse: [ each ] ])
]

{ #category : 'accessing' }
FRGroupRowPresenter >> members [
	"My members found among the favorites, in my order."

	^ members
]

{ #category : 'state' }
FRGroupRowPresenter >> membersInState: someStates [

	^ (members with: states collect: [ :member :state | (someStates includes: state) ifTrue: [ member ] ]) select: [ :each |
		  each isNotNil ]
]

{ #category : 'state' }
FRGroupRowPresenter >> membersToClone [
	"The members without a clone, as the Clone button of their own row tells."

	^ self membersInState: #( #notCloned #loadedWithoutClone )
]

{ #category : 'accessing' }
FRGroupRowPresenter >> missingNames [

	^ missingNames
]

{ #category : 'accessing' }
FRGroupRowPresenter >> nameText [

	^ nameLabel label
]

{ #category : 'accessing' }
FRGroupRowPresenter >> pathText [

	^ pathLabel label
]

{ #category : 'initialization' }
FRGroupRowPresenter >> setGroup: aGroup favorites: someFavorites catalog: aCatalog [
	"Show aGroup with its members found among someFavorites, as they are in the image described by aCatalog."

	group := aGroup.
	members := aGroup membersIn: someFavorites.
	missingNames := aGroup missingNamesIn: someFavorites.
	states := members collect: [ :each | aCatalog stateOf: each ].
	branches := members collect: [ :each |
		            ((aCatalog infoFor: each) ifNotNil: [ :info | info currentVersion ]) ifNil: [ each branch ] ].
	self updatePresenters
]

{ #category : 'testing' }
FRGroupRowPresenter >> showsCheck [

	^ self isLoaded
]

{ #category : 'accessing' }
FRGroupRowPresenter >> stateDescription [
	"4 members · 3 cloned · 2 loaded · 1 missing"

	| parts |
	parts := OrderedCollection new.
	parts add: (members size = 1
		 ifTrue: [ '1 member' ]
		 ifFalse: [ members size printString , ' members' ]).
	parts add: (members size - self membersToClone size) printString , ' cloned'.
	parts add: self loadedMembers size printString , ' loaded'.
	missingNames ifNotEmpty: [ parts add: missingNames size printString , ' missing' ].
	^ ' · ' join: parts
]

{ #category : 'updating' }
FRGroupRowPresenter >> updateBackground [
	"Give my row the shade of blue of what my members still need."

	FRFavoriteRowPresenter backgroundStyles do: [ :each | self removeStyle: each ].
	self addStyle: self backgroundStyle
]

{ #category : 'updating' }
FRGroupRowPresenter >> updatePresenters [

	nameLabel label: group name.
	pathLabel label: self memberText.
	{
		nameLabel.
		pathLabel } do: [ :each |
			self isGrey
				ifTrue: [ each addStyle: 'frNotLoaded' ]
				ifFalse: [ each removeStyle: 'frNotLoaded' ].
			each help: self stateDescription ].
	branchLabel
		label: self branchSummary;
		help: self branchSummary.
	loadedLabel
		label: (self showsCheck
			 ifTrue: [ String with: (Character value: 16r2713) ]
			 ifFalse: [ '' ]);
		help: (self showsCheck
			 ifTrue: [ 'Every member is loaded in this image' ]
			 ifFalse: [ '' ]).
	cloneButton
		enabled: self isCloneEnabled;
		help: self cloneHelp.
	loadButton
		enabled: self isLoadEnabled;
		help: self loadHelp.
	self updateBackground
]
