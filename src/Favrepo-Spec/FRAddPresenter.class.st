"
I am the dialog of the + button: a Group check box above the presenter adding a favorite. Checking it replaces that presenter by the one adding a group in my layout, unchecking it puts the favorite back, so the dialog shows what is being added and its Add button accepts it.

	(FRApplication new instantiate: FRAddPresenter) openDialog
"
Class {
	#name : 'FRAddPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'groupCheckBox',
		'favoritePresenter',
		'groupPresenter',
		'acceptBlock',
		'acceptableChangedBlock'
	],
	#category : 'Favrepo-Spec',
	#package : 'Favrepo-Spec'
}

{ #category : 'actions' }
FRAddPresenter >> accept [
	"Add the favorite or the group, and answer it."

	^ acceptBlock value: self currentPresenter accept
]

{ #category : 'accessing' }
FRAddPresenter >> beGroup: aBoolean [

	groupCheckBox state: aBoolean
]

{ #category : 'testing' }
FRAddPresenter >> canAccept [

	^ self currentPresenter canAccept
]

{ #category : 'initialization' }
FRAddPresenter >> connectPresenters [

	groupCheckBox whenChangedDo: [ :isGroup | self showGroup: isGroup ]
]

{ #category : 'accessing' }
FRAddPresenter >> currentPresenter [
	"The nested presenter for what is being added."

	^ self isGroup
		  ifTrue: [ groupPresenter ]
		  ifFalse: [ favoritePresenter ]
]

{ #category : 'layout' }
FRAddPresenter >> defaultLayout [
	"Kept in a slot: #showGroup: swaps the nested presenter in it."

	^ layout := SpBoxLayout newTopToBottom
		            spacing: 4;
		            add: groupCheckBox expand: false;
		            add: favoritePresenter;
		            yourself
]

{ #category : 'accessing' }
FRAddPresenter >> favoritePresenter [

	^ favoritePresenter
]

{ #category : 'accessing' }
FRAddPresenter >> groupPresenter [

	^ groupPresenter
]

{ #category : 'initialization' }
FRAddPresenter >> initialize [

	super initialize.
	acceptBlock := [ :favoriteOrGroup |  ].
	acceptableChangedBlock := [ ]
]

{ #category : 'initialization' }
FRAddPresenter >> initializeDialogWindow: aDialogWindowPresenter [

	| okButton |
	aDialogWindowPresenter addButton: 'Cancel' do: [ :dialog |
		dialog
			triggerCancelAction;
			close ].
	okButton := aDialogWindowPresenter addDefaultButton: 'Add' do: [ :dialog |
		            self accept.
		            dialog close ].
	okButton enabled: self canAccept.
	acceptableChangedBlock := [ okButton enabled: self canAccept ]
]

{ #category : 'initialization' }
FRAddPresenter >> initializePresenters [

	groupCheckBox := self newCheckBox
		                 label: 'Group';
		                 help: 'Add a group of favorites instead of a favorite';
		                 state: false;
		                 yourself.
	favoritePresenter := self instantiate: FRAddFavoritePresenter.
	groupPresenter := self instantiate: FRGroupPresenter.
	favoritePresenter whenInputChangedDo: [ acceptableChangedBlock value ].
	groupPresenter whenInputChangedDo: [ acceptableChangedBlock value ]
]

{ #category : 'initialization' }
FRAddPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'Add';
		initialExtent: 520 @ 500
]

{ #category : 'accessing' }
FRAddPresenter >> isGroup [

	^ groupCheckBox state
]

{ #category : 'actions' }
FRAddPresenter >> showGroup: aBoolean [
	"Show the presenter adding a group when aBoolean, the one adding a favorite otherwise."

	| shown hidden |
	shown := self currentPresenter.
	hidden := aBoolean
		          ifTrue: [ favoritePresenter ]
		          ifFalse: [ groupPresenter ].
	(layout children includes: hidden) ifTrue: [ layout replace: hidden with: shown ].
	acceptableChangedBlock value
]

{ #category : 'accessing' }
FRAddPresenter >> shownPresenter [
	"The nested presenter in the layout."

	^ layout children last
]

{ #category : 'api' }
FRAddPresenter >> whenAcceptedDo: aBlock [
	"aBlock receives the favorite or group to select after accepting."

	acceptBlock := aBlock
]
