"
I add a group of favorites, or edit one (#beEditing:). The members are the checked favorites, in the order of the list: Up and Down change that order, which is the order a group clones and loads its members in. New favorite… adds a favorite with the usual dialog and checks it.

The name of a group must differ from the names of the other groups and of the favorites, since they share the favorites window and its filter.

	(FRApplication new instantiate: FRGroupPresenter) openDialog
"
Class {
	#name : 'FRGroupPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'editedGroup',
		'acceptBlock',
		'names',
		'checkedNames',
		'nameInput',
		'memberTable',
		'upButton',
		'downButton',
		'newFavoriteButton',
		'membersChangedBlock',
		'repositoryFavorites'
	],
	#category : 'Favrepo-Spec',
	#package : 'Favrepo-Spec'
}

{ #category : 'actions' }
FRGroupPresenter >> accept [
	"Save the group described by the dialog, after adding its checked repositories as favorites; answer it, or the existing group with the same name."

	| group |
	self addCheckedRepositoriesAsFavorites.
	group := FRGroup name: self nameText members: self memberNames.
	group := [
		         editedGroup
			         ifNil: [ self application groupStore add: group ]
			         ifNotNil: [ self application groupStore replace: editedGroup with: group ] ]
		         on: FRDuplicateFavoriteError
		         do: [ :error |
			         self application tell: error messageText.
			         error favorite ].
	acceptBlock value: group.
	^ group
]

{ #category : 'accessing' }
FRGroupPresenter >> acceptLabel [

	^ editedGroup ifNil: [ 'Add' ] ifNotNil: [ 'Save' ]
]

{ #category : 'private' }
FRGroupPresenter >> addCheckedRepositoriesAsFavorites [
	"Add as favorites the checked repositories of the image, so that every member of the group is a favorite."

	repositoryFavorites select: [ :each | self isChecked: each name ] thenDo: [ :each |
		[ self application store add: each ]
			on: FRDuplicateFavoriteError
			do: [ :error | error return: nil ] ].
	repositoryFavorites := repositoryFavorites reject: [ :each | self isChecked: each name ]
]

{ #category : 'actions' }
FRGroupPresenter >> addMemberNamed: aName [
	"A favorite was just added: put it in the list if needed and check it."

	repositoryFavorites := repositoryFavorites reject: [ :each | each hasName: aName ].
	(names includes: aName) ifFalse: [ names add: aName ].
	checkedNames add: aName.
	self updateTable.
	self membersChanged
]

{ #category : 'api' }
FRGroupPresenter >> beEditing: aGroup [
	"Edit aGroup: its members come first, checked and in its order, missing ones included."

	editedGroup := aGroup.
	nameInput text: aGroup name.
	names := (aGroup memberNames , (names reject: [ :each | aGroup includesMemberNamed: each ])) asOrderedCollection.
	checkedNames := aGroup memberNames asSet.
	self updateTable
]

{ #category : 'testing' }
FRGroupPresenter >> canAccept [
	"A name no other group or favorite has, and at least one member."

	| name |
	name := self nameText.
	name isEmpty ifTrue: [ ^ false ].
	self memberNames ifEmpty: [ ^ false ].
	(self application store favorites anySatisfy: [ :each | each hasName: name ]) ifTrue: [ ^ false ].
	^ (self application groupStore groups anySatisfy: [ :each |
		   (each hasName: name) and: [ editedGroup isNil or: [ (editedGroup isSameAs: each) not ] ] ]) not
]

{ #category : 'actions' }
FRGroupPresenter >> check: aName [

	checkedNames add: aName.
	self membersChanged
]

{ #category : 'layout' }
FRGroupPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  spacing: 4;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 4;
			   add: 'Name:' width: 60;
			   add: nameInput;
			   yourself)
		  expand: false;
		  add: memberTable;
		  add: (SpBoxLayout newLeftToRight
			   spacing: 4;
			   add: upButton expand: false;
			   add: downButton expand: false;
			   addLast: newFavoriteButton expand: false;
			   yourself)
		  expand: false;
		  yourself
]

{ #category : 'initialization' }
FRGroupPresenter >> initialize [

	super initialize.
	acceptBlock := [ :group |  ]
]

{ #category : 'initialization' }
FRGroupPresenter >> initializeDialogWindow: aDialogWindowPresenter [

	| okButton |
	aDialogWindowPresenter addButton: 'Cancel' do: [ :dialog |
		dialog
			triggerCancelAction;
			close ].
	okButton := aDialogWindowPresenter addDefaultButton: self acceptLabel do: [ :dialog |
		            self accept.
		            dialog close ].
	okButton enabled: self canAccept.
	nameInput whenTextChangedDo: [ okButton enabled: self canAccept ].
	self whenMembersChangedDo: [ okButton enabled: self canAccept ]
]

{ #category : 'initialization' }
FRGroupPresenter >> initializePresenters [

	| favorites |
	favorites := self application store favorites.
	repositoryFavorites := self repositoryFavoritesBesides: favorites.
	names := favorites collect: [ :each | each name ] as: OrderedCollection.
	names addAll: (repositoryFavorites collect: [ :each | each name ]).
	checkedNames := Set new.
	nameInput := self newTextInput
		             placeholder: 'Group name';
		             yourself.
	memberTable := self newMemberTable.
	upButton := self newButton
		            label: 'Up';
		            help: 'Move the selected favorite up: members are cloned and loaded in this order';
		            action: [ self moveSelectedBy: -1 ];
		            yourself.
	downButton := self newButton
		              label: 'Down';
		              help: 'Move the selected favorite down: members are cloned and loaded in this order';
		              action: [ self moveSelectedBy: 1 ];
		              yourself.
	newFavoriteButton := self newButton
		                     label: 'New favorite' , (String with: (Character value: 16r2026));
		                     help: 'Add a favorite and make it a member';
		                     action: [ self openNewFavoriteDialog ];
		                     yourself.
	self updateTable
]

{ #category : 'initialization' }
FRGroupPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: (editedGroup ifNil: [ 'Add group' ] ifNotNil: [ 'Edit group' ]);
		initialExtent: 420 @ 420
]

{ #category : 'testing' }
FRGroupPresenter >> isChecked: aName [

	^ checkedNames includes: aName
]

{ #category : 'testing' }
FRGroupPresenter >> isRepository: aName [
	"Whether aName is a repository of the image that becomes a favorite when the group is saved with it."

	^ repositoryFavorites anySatisfy: [ :each | each hasName: aName ]
]

{ #category : 'private' }
FRGroupPresenter >> kindTextOf: aName [

	^ (self isRepository: aName)
		  ifTrue: [ 'repository, added as favorite' ]
		  ifFalse: [ '' ]
]

{ #category : 'accessing' }
FRGroupPresenter >> memberNames [
	"The checked names, in the order of the list."

	^ (names select: [ :each | self isChecked: each ]) asArray
]

{ #category : 'private' }
FRGroupPresenter >> membersChanged [

	membersChangedBlock ifNotNil: [ :block | block value ]
]

{ #category : 'actions' }
FRGroupPresenter >> moveSelectedBy: anOffset [
	"Move the selected name up (-1) or down (1) in the list, keeping it selected."

	| name index newIndex |
	name := memberTable selectedItem ifNil: [ ^ self ].
	index := names indexOf: name.
	newIndex := index + anOffset.
	(newIndex between: 1 and: names size) ifFalse: [ ^ self ].
	names swap: index with: newIndex.
	self updateTable.
	memberTable selectItem: name.
	self membersChanged
]

{ #category : 'accessing' }
FRGroupPresenter >> nameText [

	^ nameInput text trimBoth
]

{ #category : 'accessing' }
FRGroupPresenter >> nameText: aString [

	nameInput text: aString
]

{ #category : 'accessing' }
FRGroupPresenter >> names [
	"The favorite names in the order of the list."

	^ names asArray
]

{ #category : 'initialization' }
FRGroupPresenter >> newMemberTable [
	"The table of the favorites and repositories to check as members, telling which repositories will become favorites."

	^ self newTable
		  addColumn: ((SpCheckBoxTableColumn evaluated: [ :name | self isChecked: name ])
			   width: 24;
			   onActivation: [ :name | self check: name ];
			   onDeactivation: [ :name | self uncheck: name ];
			   yourself);
		  addColumn: (SpStringTableColumn title: 'Favorite' evaluated: [ :name | name ]);
		  addColumn: (SpStringTableColumn title: 'Kind' evaluated: [ :name | self kindTextOf: name ]);
		  hideColumnHeaders;
		  yourself
]

{ #category : 'actions' }
FRGroupPresenter >> openNewFavoriteDialog [

	(self application instantiate: FRAddFavoritePresenter)
		whenAcceptedDo: [ :favorite | self addMemberNamed: favorite name ];
		openDialog
]

{ #category : 'private' }
FRGroupPresenter >> repositoryFavoritesBesides: someFavorites [
	"The favorites proposed for the repositories of the image that are not among someFavorites, sorted by name; a repository whose URL is unknown is left out."

	| finder |
	finder := self application upstreamFinder.
	^ (self application catalog availableFor: someFavorites)
		  collect: [ :each | each asFavoriteFrom: finder ]
		  thenSelect: [ :each | each isNotNil ]
]

{ #category : 'actions' }
FRGroupPresenter >> select: aName [

	memberTable selectItem: aName
]

{ #category : 'actions' }
FRGroupPresenter >> uncheck: aName [

	checkedNames remove: aName ifAbsent: [ ].
	self membersChanged
]

{ #category : 'private' }
FRGroupPresenter >> updateTable [

	memberTable items: names asArray
]

{ #category : 'api' }
FRGroupPresenter >> whenAcceptedDo: aBlock [
	"aBlock receives the group to select after accepting: the new or edited one, or the existing one with the same name."

	acceptBlock := aBlock
]

{ #category : 'api' }
FRGroupPresenter >> whenInputChangedDo: aBlock [
	"aBlock runs when the name or the members #canAccept depends on change."

	nameInput whenTextChangedDo: [ aBlock value ].
	self whenMembersChangedDo: aBlock
]

{ #category : 'private' }
FRGroupPresenter >> whenMembersChangedDo: aBlock [

	membersChangedBlock := aBlock
]
