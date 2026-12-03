"
I check the favorites list of `FRFavoritesPresenter` and its rows: that an action on a row keeps that row selected once the rows are rebuilt, and that the rows still to be loaded stand out.

## Design Rationale

- I build my presenter on `FRFavoriteStore class>>exampleInMemory` and `FRCatalog class>>exampleSmallImage`, so I never read nor write your real favorites file and do not depend on what the image has loaded.
- I never open a window: selection and styles are presenter state, kept without a widget.
"
Class {
	#name : 'FRFavoritesPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter'
	],
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'running' }
FRFavoritesPresenterTest >> setUp [

	| app |
	super setUp.
	app := FRApplication new.
	app
		store: FRFavoriteStore exampleInMemory;
		catalog: FRCatalog exampleSmallImage.
	presenter := app instantiate: FRFavoritesPresenter
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testChangeBranchSelectsTheChangedFavorite [

	presenter selectFavoriteNamed: 'Roassal'.
	presenter changeBranch: 'dev' of: (presenter rowNamed: 'Favrepo') favorite.
	self assert: presenter selectedFavorite name equals: 'Favrepo'
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testClonedRowHasToLoadBackground [

	self assert: (presenter rowNamed: 'Favrepo') styles asArray equals: #( 'frToLoad' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoadedRowHasLoadedBackground [

	presenter application store add: FRRepositoryInfo exampleLoadedOnATag asFavorite.
	presenter refresh.
	self assert: (presenter rowNamed: 'Microdown') styles asArray equals: #( 'frLoaded' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testLoadedWithoutCloneRowHasToCloneBackground [

	self assert: (presenter rowNamed: 'Roassal') styles asArray equals: #( 'frToClone' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testNotClonedRowHasToCloneBackground [

	self assert: (presenter rowNamed: 'Mustache') styles asArray equals: #( 'frToClone' )
]

{ #category : 'tests' }
FRFavoritesPresenterTest >> testRefreshSelectingSelectsTheGivenFavorite [

	presenter selectFavoriteNamed: 'Roassal'.
	presenter refreshSelecting: (presenter rowNamed: 'Favrepo') favorite.
	self assert: presenter selectedFavorite name equals: 'Favrepo'
]
