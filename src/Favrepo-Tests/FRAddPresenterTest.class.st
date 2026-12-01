"
I check the dialog of the + button: it adds a favorite until its Group check box is checked, which swaps in the presenter adding a group.
"
Class {
	#name : 'FRAddPresenterTest',
	#superclass : 'FRSpecTestCase',
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'running' }
FRAddPresenterTest >> setUp [

	super setUp.
	presenter := application instantiate: FRAddPresenter.
	presenter layout
]

{ #category : 'tests' }
FRAddPresenterTest >> testAcceptAddsAFavorite [

	| accepted |
	presenter whenAcceptedDo: [ :each | accepted := each ].
	presenter favoritePresenter urlText: 'git@github.com:Ducasse/Cozy.git'.
	self assert: presenter canAccept.
	presenter accept.
	self assert: (self storedNames includes: 'Cozy').
	self assert: accepted name equals: 'Cozy'
]

{ #category : 'tests' }
FRAddPresenterTest >> testAcceptAddsAGroupWhenChecked [

	| accepted |
	presenter whenAcceptedDo: [ :each | accepted := each ].
	presenter beGroup: true.
	self deny: presenter canAccept.
	presenter groupPresenter
		nameText: 'Dev';
		check: 'Seaside'.
	self assert: presenter canAccept.
	presenter accept.
	self assert: (application groupStore groupNamed: 'Dev' ifNone: [ nil ]) memberNames equals: #( 'Seaside' ).
	self assert: accepted isGroup.
	self assert: self storedNames equals: #( 'Favrepo' 'Roassal' 'Seaside' )
]

{ #category : 'tests' }
FRAddPresenterTest >> testCheckingGroupShowsTheGroupPresenter [

	presenter beGroup: true.
	self assert: presenter shownPresenter identicalTo: presenter groupPresenter.
	self deny: (presenter layout children includes: presenter favoritePresenter)
]

{ #category : 'tests' }
FRAddPresenterTest >> testOpensOnAFavorite [

	self deny: presenter isGroup.
	self assert: presenter shownPresenter identicalTo: presenter favoritePresenter
]

{ #category : 'tests' }
FRAddPresenterTest >> testUncheckingGroupShowsTheFavoriteAgain [

	presenter beGroup: true.
	presenter beGroup: false.
	self assert: presenter shownPresenter identicalTo: presenter favoritePresenter.
	self assert: presenter layout children size equals: 2
]
