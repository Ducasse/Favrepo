"
I represent the main window of the favorites tool: the favorite repositories of the user, one row each, sorted by name, under a toolbar and above a filter on their names. I hold one `FRFavoriteRowPresenter` per favorite in a `SpEasyComponentListPresenter`, and run for the rows what changes the favorites file or the image (`loadFavorite:`, `cloneFavorite:`, `changeBranch:of:`). Key messages are `refresh` and `selectFavoriteNamed:`.

## Examples

```
FRFavoritesPresenter exampleInMemory
```

## Design Rationale

- `refresh` rebuilds every row from the favorites file and a fresh catalog: the file is shared with other images, and Iceberg may have changed the image meanwhile.
- The filter only chooses among the rows already built (`showMatchingRows`): typing does not read the file nor look at the image again.
- The filter looks at the name of a favorite, not at its owner, ignoring case and surrounding spaces.
- Adding or editing a favorite that the filter would hide clears the filter, so that the user sees the result.
- Removing a favorite asks no confirmation: only the bookmark goes, and + adds it back.

## Usage

1. `FRApplication>>start` instantiates and opens me, or brings to the front the window already open.
2. My application gives me the store, the catalog and the loader, and shows the dialogs.
3. The rows call me back (`loadFavorite:`, `cloneFavorite:`, `changeBranch:of:`); `FRAddFavoritePresenter` gives me the favorite added or edited (`favoriteAccepted:`).
4. `updateFavrepo` closes me and starts the application again when new code was loaded (`reopen`).

## Implementation Notes

- The rows are set again once the window is open (`initializeWindow:`): built before, the list misses that it needs a scroll bar.
- `rows` and `rowNamed:` only know the rows shown; `allRows` holds also the ones the filter hides.
"
Class {
	#name : 'FRFavoritesPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'addButton',
		'list',
		'refreshButton',
		'icebergButton',
		'helpButton',
		'updateButton',
		'filterInput',
		'allRows',
		'saveButton'
	],
	#category : 'Favrepo-Spec',
	#package : 'Favrepo-Spec'
}

{ #category : 'examples' }
FRFavoritesPresenter class >> exampleInMemory [
	"Open the favorites window on example favorites and the small example image: Roassal is loaded (check mark), Favrepo, Mustache and Seaside are grey with a Load button."

	<example>
	^ self instanceInMemory open
]

{ #category : 'help' }
FRFavoritesPresenter class >> helpText [
	"What the help button shows, in Microdown."

	^ '# Favorite repositories

Keep the Git repositories you work on at hand, and clone and load them with Iceberg in one click. Your favorites are shared by all your images: they are kept in the Pharo preferences folder (`pharo/iceberg-favorites.ston`).

## The toolbar

- **Iceberg** opens Iceberg on all the repositories of the image.
- **Update** (the rightmost button) updates Favrepo itself in this image: it fetches the clone Favrepo was loaded from, pulls the new commits of its branch and loads them, then opens the window again. Nothing is pulled into a clone with uncommitted changes.
- **Refresh** takes the branches from Iceberg and checks again what is loaded.
- **Save** (the disk) writes the favorites of the window, also the ones the filter hides, to the favorites file. Every change is already saved as you make it: use it to write the file again, for example after it was deleted or edited by hand.
- **+** adds a favorite (the default choice) or a group of favorites. For a favorite, type its URL, or pick a repository Iceberg already knows.
- **?** shows this help.

## The filter

- **Filter by project name** (the field at the bottom) shows only the favorites whose name contains the text, ignoring case, and the groups whose name or one of whose members contains it. Clear it to see all of them again.

## Groups

A group gathers favorites you work on together, such as Pharo, Spec, NewTools and Iceberg, so you can act on them at once or one by one: its members keep their own rows. Groups are listed first, with a folder icon and their members instead of a project path. They are kept next to the favorites, in `pharo/iceberg-favorite-groups.ston`.

- **Clone** clones the members without a clone; **Load** clones if needed and loads every member; **Define bottom branch** creates the bottom branch in each cloned member. They go through the members in the order of the group and go on when one fails, then report what was done, what failed and what was skipped.
- Instead of a branch list, a group shows how many members are on each branch. Its check mark tells that every member is loaded; it is grey while none is.
- A member that is not a favorite any more is shown with a `?` and skipped.
- **Create branch in every member…** (row menu of a group) asks for a branch name, then creates and checks out that branch at the current commit of each cloned member, without loading anything. A member that already has the branch is reported, the others get it.
- **Edit…** changes the name of the group, its members and their order (Up and Down); **New favorite…** adds a favorite and makes it a member.
- **Remove from favorites** on a group removes the group only, never its favorites. Removing a favorite that belongs to groups asks first, then takes it out of them; renaming a favorite renames it in its groups.

## A row

- The name and the `owner/project` of the favorite. A check mark tells that its code is loaded; a grey row that nothing is loaded.
- **Clone** (the down arrow) clones the repository with Iceberg without loading it. A clone left on disk by Iceberg''s Forget is registered again.
- **Clone of code the image already has**: projects that came with the image, such as NewTools, Spec2 or Pharo itself, are loaded but have no clone. Clone is offered for them: your clone (for example your fork, even when it is behind) is attached to the loaded code instead of being registered apart. The clone is put, without loading anything, on a branch `image-<commit>` at the commit the image was built from, so the image and the clone are in sync. The project it was forked from is added as a remote named after its owner, as Iceberg does, and fetched. Commits go to your fork (`origin`).
- **The branch list** chooses the branch or tag to load.
- **Load** clones if needed, switches to the branch, and loads the baseline (its default group) with Metacello, keeping the projects already loaded.
- **Double-click** opens the Iceberg browser of the repository.

## The row menu

- **Edit…** changes the URL, name or branch of the favorite.
- **Remove from favorites** (Delete key) removes the bookmark only: the clone and the loaded code stay, and + adds it back.
- **Define bottom branch** creates and checks out the branch `<ISO date>-Bottom` (for example `2026-11-15-Bottom`) at the current commit of the clone, without loading anything. Bottom branches are the clean bases your work and integration branches start from.
- **Create Pharo integration branch…** is for Pharo external projects, the projects `BaselineOfPharo` loads from other repositories (`<externalProject>` methods: NewTools, Spec, Roassal, Microdown, Iceberg, Toplo…). It asks for a branch name and creates that branch in the clone of the project, where you then commit and push. In your Pharo fork, it creates the same branch whose `BaselineOfPharo` loads the project from your fork at that branch, commits that one-line change, pushes it, and puts Pharo back on its Bottom branch. It warns you when a clone is not on a Bottom branch, so integration branches never pile up. You need a clone of your Pharo fork.
- **Open Pharo integration PR** opens the GitHub pull request of the Pharo branch named like the branch of the clone. It first checks that this branch is pushed to your fork: the Pharo build loads it from there and validates your change (new packages, dependency order) in the whole system.
'
]

{ #category : 'instances' }
FRFavoritesPresenter class >> instanceInMemory [
	"The favorites presenter of the example application, not opened."

	<sampleInstance>
	^ FRApplication exampleInMemory instantiate: self
]

{ #category : 'actions' }
FRFavoritesPresenter >> browseFavorite: aFavoriteOrGroup [
	"Open Iceberg on the repository of a favorite; nothing happens for a group or while Iceberg does not have the repository."

	aFavoriteOrGroup isGroup ifTrue: [ ^ self ].
	(self application catalog registeredRepositoryFor: aFavoriteOrGroup) ifNotNil: [ :repository |
		self application browseRepository: repository ]
]

{ #category : 'testing' }
FRFavoritesPresenter >> canCreateBranchInMembersOfSelection [
	"Whether the selection is a group with a cloned member."

	^ self selectedFavorite
		  ifNil: [ false ]
		  ifNotNil: [ :selected | selected isGroup and: [ (self rowNamed: selected name) isBottomBranchEnabled ] ]
]

{ #category : 'testing' }
FRFavoritesPresenter >> canCreatePharoIntegrationOfSelection [
	"Whether the selected favorite is a Pharo external project with a clone; never for a group."

	^ self selectedFavorite ifNil: [ false ] ifNotNil: [ :favorite |
		  favorite isGroup not and: [
			  (self rowNamed: favorite name) isBottomBranchEnabled and: [
				  (self application newPharoIntegrationFor: favorite) isExternalProject ] ] ]
]

{ #category : 'testing' }
FRFavoritesPresenter >> canDefineBottomBranchOfSelection [
	"Whether the selected favorite has a clone to create a bottom branch in."

	^ self selectedFavorite ifNil: [ false ] ifNotNil: [ :favorite | (self rowNamed: favorite name) isBottomBranchEnabled ]
]

{ #category : 'testing' }
FRFavoritesPresenter >> canOpenPharoIntegrationPullRequestOfSelection [
	"Whether the Pharo clone has the integration branch of the selected favorite."

	^ self canCreatePharoIntegrationOfSelection and: [
		  (self application newPharoIntegrationFor: self selectedFavorite) hasPharoIntegrationBranch ]
]

{ #category : 'actions' }
FRFavoritesPresenter >> changeBranch: aString of: aFavorite [
	"Make aFavorite follow the branch aString, then show it again, keeping it selected."

	self application store replace: aFavorite with: (aFavorite withBranch: aString).
	self refreshSelecting: aFavorite
]

{ #category : 'actions' }
FRFavoritesPresenter >> cloneFavorite: aFavorite [
	"Clone aFavorite with a progress bar, without loading it, then show its new state, keeping it selected."

	(self rowNamed: aFavorite name) ifNotNil: [ :row | row beCloning ].
	self application
		run: [
			self countCloneOf: aFavorite during: [
				[ self application newLoader clone: aFavorite ]
					on: Error
					do: [ :error | self application reportFailure: error messageText titled: ('Cloning {1} failed' format: { aFavorite name }) ] ].
			self refreshSelecting: aFavorite ]
		titled: ('Cloning {1}' format: { aFavorite name })
]

{ #category : 'actions' }
FRFavoritesPresenter >> cloneGroup: aGroup [
	"Clone the members of aGroup without a clone, in order, going on after a failure, then report, keeping the group selected."

	| row |
	row := self rowNamed: aGroup name.
	row beCloning.
	self application
		run: [
			self
				run: [ :each | self countCloneOf: each during: [ self application newLoader clone: each ] ]
				on: row membersToClone
				skipping: (self skippedOf: row except: row membersToClone because: 'already cloned')
				of: aGroup
				titled: 'Cloning'.
			self refreshSelecting: aGroup ]
		titled: ('Cloning {1}' format: { aGroup name })
]

{ #category : 'private' }
FRFavoritesPresenter >> confirmRemovalFromGroupsOf: aFavorite [
	"Ask before removing a favorite that groups use; true when it is in none."

	| groups |
	groups := self application groupStore groupsIncludingMemberNamed: aFavorite name.
	groups ifEmpty: [ ^ true ].
	^ self application
		  confirm: ('{1} is in the groups {2}; it will be removed from them.' format: {
			   aFavorite name.
			   (', ' join: (groups collect: [ :each | each name ])) })
		  titled: 'Remove from favorites'
]

{ #category : 'initialization' }
FRFavoritesPresenter >> connectPresenters [

	list whenActivatedDo: [ :selection | selection selectedItem ifNotNil: [ :row | self browseFavorite: row favorite ] ].
	filterInput whenTextChangedDo: [ self showMatchingRows ].
	"Workaround for Spec before pharo-spec/Spec#1982: the list view gives every row the default height, cutting our two-line rows. Remove once the Pharo 14 build has it."
	list contentView whenBuiltDo: [ list contentView adapter widget beRowNotHomogeneous ]
]

{ #category : 'private' }
FRFavoritesPresenter >> countCloneOf: aFavorite during: aBlock [
	"Run aBlock and record a clone of aFavorite in the store when aBlock created its clone directory."

	| hadClone |
	hadClone := self hasCloneDirectory: aFavorite.
	aBlock value.
	(hadClone not and: [ self hasCloneDirectory: aFavorite ]) ifTrue: [ self application store recordCloneOf: aFavorite ]
]

{ #category : 'actions' }
FRFavoritesPresenter >> createBranch: aString inMembersOf: aGroup [
	"Create the branch aString in the clone of each cloned member of aGroup, going on after a failure, then report."

	| row |
	row := self rowNamed: aGroup name.
	self
		run: [ :each | self application newLoader createBranch: aString for: each ]
		on: row clonedMembers
		skipping: (self skippedOf: row except: row clonedMembers because: 'no clone')
		of: aGroup
		titled: ('Branch {1} in' format: { aString }).
	self refresh
]

{ #category : 'actions' }
FRFavoritesPresenter >> createBranchInMembersOf: aGroup [
	"Ask for a branch name and create that branch in the clone of each cloned member of aGroup, going on after a failure, then report."

	| name |
	name := self application request: 'Branch to create in every cloned member' initialAnswer: '' titled: aGroup name.
	name isEmptyOrNil ifTrue: [ ^ self ].
	self createBranch: name trimBoth inMembersOf: aGroup
]

{ #category : 'actions' }
FRFavoritesPresenter >> createPharoIntegrationBranchOf: aFavorite [
	"Ask the name of the integration branch, create it in the clone of aFavorite and in Pharo, then tell what was done."

	| name |
	name := self application
		        request: ('Name of the branch to create in {1} and in Pharo' format: { aFavorite name })
		        initialAnswer: ''
		        titled: 'Pharo integration branch'.
	name ifNil: [ ^ self ].
	[
		self application
			run: [
					((self application newPharoIntegrationFor: aFavorite) createBranch: name trimBoth) ifNotNil: [ :report |
						self application report: report titled: 'Pharo integration branch' ] ]
			titled: ('Creating the Pharo integration branch {1}' format: { name }) ]
		on: Error
		do: [ :error | self application reportFailure: error messageText titled: 'Pharo integration branch not created' ].
	self refresh
]

{ #category : 'layout' }
FRFavoritesPresenter >> defaultLayout [
	"The toolbar buttons get a fixed size: at their default width of 100 pixels the toolbar is wider than the window, and the rows grow with it until Load and the check mark fall outside."

	| fixedSize |
	fixedSize := [ :width |
		             [ :constraints |
			             constraints
				             width: width;
				             height: 28 ] ].
	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (SpBoxLayout newLeftToRight
			   vAlignCenter;
			   spacing: 4;
			   add: icebergButton withConstraints: (fixedSize value: 100);
			   addLast: refreshButton withConstraints: (fixedSize value: 40);
			   addLast: saveButton withConstraints: (fixedSize value: 40);
			   addLast: addButton withConstraints: (fixedSize value: 40);
			   addLast: helpButton withConstraints: (fixedSize value: 40);
			   addLast: updateButton withConstraints: (fixedSize value: 40);
			   yourself)
		  expand: false;
		  add: list;
		  add: filterInput expand: false;
		  yourself
]

{ #category : 'actions' }
FRFavoritesPresenter >> defineBottomBranchOf: aFavoriteOrGroup [
	"Create today's bottom branch in the clone of a favorite, or of each cloned member of a group, then show the new state."

	aFavoriteOrGroup isGroup ifTrue: [ ^ self defineBottomBranchOfGroup: aFavoriteOrGroup ].
	[
		| name |
		name := self application newLoader defineBottomBranchFor: aFavoriteOrGroup.
		self application tell: ('{1}: branch {2} created and checked out' format: {
			 aFavoriteOrGroup name.
			 name }) ]
		on: Error
		do: [ :error |
			self application reportFailure: error messageText titled: ('Bottom branch of {1} failed' format: { aFavoriteOrGroup name }) ].
	self refresh
]

{ #category : 'actions' }
FRFavoritesPresenter >> defineBottomBranchOfGroup: aGroup [
	"Create today's bottom branch in the clone of each cloned member of aGroup, going on after a failure, then report."

	| row |
	row := self rowNamed: aGroup name.
	self
		run: [ :each | self application newLoader defineBottomBranchFor: each ]
		on: row clonedMembers
		skipping: (self skippedOf: row except: row clonedMembers because: 'no clone')
		of: aGroup
		titled: 'Bottom branch'.
	self refresh
]

{ #category : 'actions' }
FRFavoritesPresenter >> favoriteAccepted: aFavorite [
	"Show and select the favorite just added or edited, clearing the filter when it would hide it."

	self refresh.
	(self rowNamed: aFavorite name) ifNil: [ filterInput text: '' ].
	self selectFavoriteNamed: aFavorite name
]

{ #category : 'accessing' }
FRFavoritesPresenter >> favoritesList [

	^ list
]

{ #category : 'accessing' }
FRFavoritesPresenter >> filterInput [

	^ filterInput
]

{ #category : 'private' }
FRFavoritesPresenter >> hasCloneDirectory: aFavorite [

	^ [ (aFavorite cloneDirectoryIn: self application catalog clonesLocation) exists ]
		  on: Error
		  do: [ false ]
]

{ #category : 'accessing' }
FRFavoritesPresenter >> icebergButton [

	^ icebergButton
]

{ #category : 'initialization' }
FRFavoritesPresenter >> initializePharoIntegrationMenu [
	"The items to validate a branch of a Pharo external project in the full Pharo build."

	list
		addActionWith: [ :action |
				action
					name: 'Create Pharo integration branch…';
					description:
						'Create a branch in this clone and, in your Pharo fork, the same branch loading it from your fork (Pharo external projects only)';
					actionEnabled: [ self canCreatePharoIntegrationOfSelection ];
					action: [ self createPharoIntegrationBranchOf: self selectedFavorite ] ];
		addActionWith: [ :action |
				action
					name: 'Open Pharo integration PR';
					description: 'Open the pull request of the Pharo branch named like the branch of this clone (Pharo external projects only)';
					actionEnabled: [ self canOpenPharoIntegrationPullRequestOfSelection ];
					action: [ self openPharoIntegrationPullRequestOf: self selectedFavorite ] ]
]

{ #category : 'initialization' }
FRFavoritesPresenter >> initializePresenters [

	icebergButton := self newButton
		                 label: 'Iceberg';
		                 icon: self application icebergIcon;
		                 help: 'Open Iceberg on all the repositories of the image';
		                 action: [ self application openIceberg ];
		                 yourself.
	updateButton := self newButton
		                icon: (self iconNamed: #smallUpdate);
		                help: 'Fetch Favrepo and load its new commits into this image';
		                action: [ self updateFavrepo ];
		                yourself.
	refreshButton := self newButton
		                 icon: (self iconNamed: #refresh);
		                 help: 'Take the branches from Iceberg and check again what is loaded';
		                 action: [ self takeBranchesFromIceberg ];
		                 yourself.
	saveButton := self newButton
		              icon: (self iconNamed: #smallSave);
		              help: 'Save the favorites to the favorites file';
		              action: [ self saveFavorites ];
		              yourself.
	addButton := self newButton
		             icon: (self iconNamed: #add);
		             help: 'Add a favorite repository';
		             action: [ self openAddDialog ];
		             yourself.
	helpButton := self newButton
		              icon: (self iconNamed: #help);
		              help: 'What Favorite repositories can do';
		              action: [ self application showHelp: self class helpText ];
		              yourself.
	filterInput := self newSearchInput
		               placeholder: 'Filter by project name';
		               help: 'Show only the favorites whose name contains this text';
		               yourself.
	list := self instantiate: SpEasyComponentListPresenter.
	list activateOnDoubleClick.
	self initializeRowMenu.
	self refresh
]

{ #category : 'initialization' }
FRFavoritesPresenter >> initializeRowMenu [
	"The context menu of a row: Edit, Remove from favorites, Define bottom branch, for Pharo external projects the integration branch and its pull request, and for a group a branch created in every member."

	list
		addActionWith: [ :action |
			action
				name: 'Edit…';
				actionEnabled: [ self selectedFavorite isNotNil ];
				action: [ self openEditDialogOn: self selectedFavorite ] ];
		addActionWith: [ :action |
			action
				name: 'Remove from favorites';
				shortcutKey: KeyboardKey delete asKeyCombination;
				actionEnabled: [ self selectedFavorite isNotNil ];
				action: [ self removeSelectedFavorite ] ];
		addActionWith: [ :action |
			action
				name: 'Define bottom branch';
				description: 'Create and check out the branch <ISO date>-Bottom at the current commit of the clone';
				actionEnabled: [ self canDefineBottomBranchOfSelection ];
				action: [ self defineBottomBranchOf: self selectedFavorite ] ].
	self initializePharoIntegrationMenu.
	list addActionWith: [ :action |
		action
			name: 'Create branch in every member…';
			description:
				'Ask for a branch name, then create and check out that branch at the current commit of each cloned member of the group';
			actionEnabled: [ self canCreateBranchInMembersOfSelection ];
			action: [ self createBranchInMembersOf: self selectedFavorite ] ]
]

{ #category : 'initialization' }
FRFavoritesPresenter >> initializeWindow: aWindowPresenter [
	"Four rows high. The rows are set again once the window is open: built before, the list misses that it needs a scroll bar."

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Favorite repositories';
		initialExtent: 520 @ 241;
		whenOpenedDo: [ self refresh ]
]

{ #category : 'actions' }
FRFavoritesPresenter >> loadFavorite: aFavorite [
	"Clone and load aFavorite with a progress bar, then show its new state, keeping it selected."

	(self rowNamed: aFavorite name) ifNotNil: [ :row | row beLoading ].
	self application
		run: [
			self countCloneOf: aFavorite during: [
				[ self application newLoader load: aFavorite ]
					on: Error
					do: [ :error | self application reportFailure: error messageText titled: ('Loading {1} failed' format: { aFavorite name }) ] ].
			self refreshSelecting: aFavorite ]
		titled: ('Loading {1}' format: { aFavorite name })
]

{ #category : 'actions' }
FRFavoritesPresenter >> loadGroup: aGroup [
	"Clone if needed and load each member of aGroup, in order, going on after a failure, then report, keeping the group selected."

	| row |
	row := self rowNamed: aGroup name.
	row beLoading.
	self application
		run: [
			self
				run: [ :each | self countCloneOf: each during: [ self application newLoader load: each ] ]
				on: row members
				skipping: (self skippedOf: row except: row members because: '')
				of: aGroup
				titled: 'Loading'.
			self refreshSelecting: aGroup ]
		titled: ('Loading {1}' format: { aGroup name })
]

{ #category : 'actions' }
FRFavoritesPresenter >> openAddDialog [
	"Open the dialog adding a favorite, or a group once its Group check box is checked."

	(self application instantiate: FRAddPresenter)
		whenAcceptedDo: [ :favoriteOrGroup | self favoriteAccepted: favoriteOrGroup ];
		openDialog
]

{ #category : 'actions' }
FRFavoritesPresenter >> openEditDialogOn: aFavoriteOrGroup [

	aFavoriteOrGroup isGroup ifTrue: [ ^ self openGroupDialogOn: aFavoriteOrGroup ].
	(self application instantiate: FRAddFavoritePresenter)
		beEditing: aFavoriteOrGroup;
		whenAcceptedDo: [ :favorite | self favoriteAccepted: favorite ];
		openDialog
]

{ #category : 'actions' }
FRFavoritesPresenter >> openGroupDialogOn: aGroupOrNil [
	"Open the dialog adding a group, or editing aGroupOrNil."

	| dialog |
	dialog := self application instantiate: FRGroupPresenter.
	aGroupOrNil ifNotNil: [ dialog beEditing: aGroupOrNil ].
	dialog
		whenAcceptedDo: [ :group | self favoriteAccepted: group ];
		openDialog
]

{ #category : 'actions' }
FRFavoritesPresenter >> openPharoIntegrationPullRequestOf: aFavorite [
	"Open the pull request of the Pharo integration branch of aFavorite, after checking that its branch is on its fork."

	| integration |
	integration := self application newPharoIntegrationFor: aFavorite.
	[
		(integration isIntegrationBranchPushed or: [
				 self application confirmUnpushed:
					 ('{1} of {2} is not on your fork with all its commits: the Pharo build cannot load it. Open the pull request anyway?'
						  format: {
								  integration integrationBranchName.
								  aFavorite name }) ]) ifTrue: [ self application openPullRequestFor: integration ] ]
		on: Error
		do: [ :error | self application reportFailure: error messageText titled: 'Pharo integration PR' ]
]

{ #category : 'updating' }
FRFavoritesPresenter >> refresh [
	"Read the favorites and groups files again and rebuild the rows against a fresh view of the image: the groups first in file order, then the most cloned favorites."

	| catalog favorites |
	catalog := self application catalog.
	favorites := self application store favorites.
	allRows := (self application groupStore groups collect: [ :each |
		            (self instantiate: FRGroupRowPresenter)
			            favoritesPresenter: self;
			            setGroup: each favorites: favorites catalog: catalog;
			            yourself ]) , ((self sortedByCloneCount: favorites) collect: [ :each |
			            (self instantiate: FRFavoriteRowPresenter)
				            favoritesPresenter: self;
				            setFavorite: each catalog: catalog;
				            yourself ]).
	self showMatchingRows
]

{ #category : 'accessing' }
FRFavoritesPresenter >> refreshButton [

	^ refreshButton
]

{ #category : 'updating' }
FRFavoritesPresenter >> refreshSelecting: aFavoriteOrGroup [
	"Rebuild the rows like refresh, then select the row of aFavoriteOrGroup, the one an action of its row just changed."

	self refresh.
	self selectFavoriteNamed: aFavoriteOrGroup name
]

{ #category : 'actions' }
FRFavoritesPresenter >> removeFavorite: aFavoriteOrGroup [
	"Remove a group (never its favorites), or a favorite, which also leaves the groups it is in once you confirm."

	aFavoriteOrGroup isGroup ifTrue: [
		self application groupStore remove: aFavoriteOrGroup.
		^ self refresh ].
	(self confirmRemovalFromGroupsOf: aFavoriteOrGroup) ifFalse: [ ^ self ].
	self application store remove: aFavoriteOrGroup.
	self application groupStore removeMember: aFavoriteOrGroup name.
	self refresh
]

{ #category : 'actions' }
FRFavoritesPresenter >> removeSelectedFavorite [
	"Remove the selected favorite from the list only: its clone and loaded code stay, and + adds it back."

	self selectedFavorite ifNotNil: [ :favorite | self removeFavorite: favorite ]
]

{ #category : 'actions' }
FRFavoritesPresenter >> reopen [
	"Close this window and open a new one, built by the code now in the image."

	| app |
	app := self application.
	self window close.
	app start
]

{ #category : 'accessing' }
FRFavoritesPresenter >> rowNamed: aString [

	^ self rows detect: [ :each | each favorite hasName: aString ] ifNone: [ nil ]
]

{ #category : 'accessing' }
FRFavoritesPresenter >> rows [

	^ list items
]

{ #category : 'private' }
FRFavoritesPresenter >> run: aBlock on: someMembers skipping: someSkipped of: aGroup titled: aString [
	"Run aBlock on each of someMembers in order, going on after a failure, then report what worked, what failed and what was skipped."

	| done failed report |
	done := OrderedCollection new.
	failed := OrderedCollection new.
	someMembers do: [ :each |
		[
			aBlock value: each.
			done add: each name ]
			on: Error
			do: [ :error | failed add: each name , ': ' , error messageText ] ].
	report := String streamContents: [ :stream |
		          stream
			          nextPutAll: 'Done: ';
			          nextPutAll: (done ifEmpty: [ 'none' ] ifNotEmpty: [ ', ' join: done ]).
		          failed ifNotEmpty: [
			          stream
				          cr;
				          nextPutAll: 'Failed:'.
			          failed do: [ :each |
				          stream
					          cr;
					          nextPutAll: '- ';
					          nextPutAll: each ] ].
		          someSkipped ifNotEmpty: [
			          stream
				          cr;
				          nextPutAll: 'Skipped:'.
			          someSkipped do: [ :each |
				          stream
					          cr;
					          nextPutAll: '- ';
					          nextPutAll: each ] ] ].
	failed
		ifEmpty: [
			self application report: report titled: ('{1} {2}' format: {
				 aString.
				 aGroup name }) ]
		ifNotEmpty: [
			self application reportFailure: report titled: ('{1} {2} failed for {3} of {4}' format: {
				 aString.
				 aGroup name.
				 failed size.
				 someMembers size }) ]
]

{ #category : 'accessing' }
FRFavoritesPresenter >> saveButton [

	^ saveButton
]

{ #category : 'actions' }
FRFavoritesPresenter >> saveFavorites [
	"Write every favorite of the window, also the ones the filter hides, to the favorites file, then tell where. Groups have their own file, written as they change."

	| favorites |
	favorites := (allRows collect: [ :each | each favorite ]) reject: [ :each | each isGroup ].
	self application store save: favorites.
	self application tell: ('{1} favorites saved to {2}' format: {
		 favorites size.
		 self application store file fullName })
]

{ #category : 'actions' }
FRFavoritesPresenter >> selectFavoriteNamed: aString [

	(self rowNamed: aString) ifNotNil: [ :row | list selectItem: row ]
]

{ #category : 'accessing' }
FRFavoritesPresenter >> selectedFavorite [

	^ list selectedItem ifNotNil: [ :row | row favorite ]
]

{ #category : 'updating' }
FRFavoritesPresenter >> showMatchingRows [
	"Show the rows the filter accepts, keeping the selected favorite or group selected while it is shown."

	| selected pattern |
	selected := self selectedFavorite.
	pattern := filterInput text trimBoth.
	list presenters: (allRows select: [ :row | pattern isEmpty or: [ row matches: pattern ] ]).
	selected ifNotNil: [ self selectFavoriteNamed: selected name ]
]

{ #category : 'private' }
FRFavoritesPresenter >> skippedOf: aGroupRow except: someMembers because: aReason [
	"Descriptions of the members of aGroupRow left out of an action: missing ones, and the others not in someMembers for aReason."

	^ (aGroupRow missingNames collect: [ :each | each , ': not a favorite' ])
	  , ((aGroupRow members reject: [ :each | someMembers includes: each ]) collect: [ :each | each name , ': ' , aReason ])
]

{ #category : 'private' }
FRFavoritesPresenter >> sortedByCloneCount: favorites [
	"Answer favorites ordered by how many times they were cloned, most first; favorites cloned as often keep their order."

	^ favorites asArray sort: [ :a :b | a cloneCount >= b cloneCount ]
]

{ #category : 'actions' }
FRFavoritesPresenter >> takeBranchesFromIceberg [
	"Make each favorite cloned in the image follow the branch or tag Iceberg has checked out, then show the image again."

	self application store takeBranchesFrom: self application catalog.
	self refresh
]

{ #category : 'actions' }
FRFavoritesPresenter >> updateButton [

	^ updateButton
]

{ #category : 'actions' }
FRFavoritesPresenter >> updateFavrepo [
	"Update Favrepo itself in this image. When new code was loaded, open the window again so that it is built by the new code."

	| updater text |
	updater := self application selfUpdater.
	text := [ updater update ]
		        on: Error
		        do: [ :error |
		        ^ self application reportFailure: 'Favrepo could not be updated: ' , error messageText titled: 'Update Favrepo' ].
	self application report: text titled: 'Update Favrepo'.
	updater updated ifTrue: [ self reopen ]
]
