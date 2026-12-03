"
I check the dialog `FRGroupPresenter` that adds a group: it proposes the repositories of the image that are not favorites yet, and saving a group adds the checked ones as favorites.

## Design Rationale

- I build my presenter on `FRFavoriteStore class>>exampleInMemory` and `FRCatalog class>>exampleSmallImage`, so I never read nor write your real favorites and groups files. In that image, Microdown is the only repository that is not a favorite.
"
Class {
	#name : 'FRGroupPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'presenter'
	],
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'running' }
FRGroupPresenterTest >> setUp [

	| app |
	super setUp.
	app := FRApplication new.
	app
		store: FRFavoriteStore exampleInMemory;
		catalog: FRCatalog exampleSmallImage.
	presenter := app instantiate: FRGroupPresenter
]

{ #category : 'tests' }
FRGroupPresenterTest >> testAcceptAddsCheckedRepositoryAsFavorite [

	| favorite |
	presenter
		nameText: 'Docs';
		check: 'Microdown'.
	presenter accept.
	favorite := presenter application store favoriteNamed: 'Microdown' ifNone: [ nil ].
	self assert: favorite url equals: 'git@github.com:pillar-markup/Microdown.git'.
	self assert:
		((presenter application groupStore groups detect: [ :each | each hasName: 'Docs' ]) includesMemberNamed: 'Microdown')
]

{ #category : 'tests' }
FRGroupPresenterTest >> testAcceptLeavesUncheckedRepositoryOut [

	presenter
		nameText: 'Mine';
		check: 'Favrepo'.
	presenter accept.
	self deny: (presenter application store favorites anySatisfy: [ :each | each hasName: 'Microdown' ])
]

{ #category : 'tests' }
FRGroupPresenterTest >> testFavoriteIsNotARepository [

	self assert: (presenter names includes: 'Favrepo').
	self deny: (presenter isRepository: 'Favrepo')
]

{ #category : 'tests' }
FRGroupPresenterTest >> testRepositoryOfTheImageIsProposed [

	self assert: (presenter names includes: 'Microdown').
	self assert: (presenter isRepository: 'Microdown')
]
