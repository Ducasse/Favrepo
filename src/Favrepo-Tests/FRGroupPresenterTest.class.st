"
I check the dialog adding or editing a group: checked members in list order, Up and Down, the name rules, and saving to the groups store.
"
Class {
	#name : 'FRGroupPresenterTest',
	#superclass : 'FRSpecTestCase',
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'running' }
FRGroupPresenterTest >> setUp [

	super setUp.
	presenter := application instantiate: FRGroupPresenter
]

{ #category : 'tests' }
FRGroupPresenterTest >> testAcceptAddsTheGroupAndRunsTheAcceptBlock [

	| accepted |
	presenter whenAcceptedDo: [ :group | accepted := group ].
	presenter
		nameText: 'Dev';
		check: 'Seaside';
		check: 'Favrepo'.
	presenter accept.
	self assert: (application groupStore groupNamed: 'Dev' ifNone: [ nil ]) memberNames equals: #( 'Favrepo' 'Seaside' ).
	self assert: accepted name equals: 'Dev'
]

{ #category : 'tests' }
FRGroupPresenterTest >> testAddMemberNamedChecksTheNewFavorite [

	presenter addMemberNamed: 'Iceberg'.
	self assert: presenter names last equals: 'Iceberg'.
	self assert: presenter memberNames equals: #( 'Iceberg' )
]

{ #category : 'tests' }
FRGroupPresenterTest >> testCannotAcceptWithoutNameOrMembers [

	self deny: presenter canAccept.
	presenter nameText: 'Dev'.
	self deny: presenter canAccept.
	presenter check: 'Favrepo'.
	self assert: presenter canAccept
]

{ #category : 'tests' }
FRGroupPresenterTest >> testCannotTakeTheNameOfAFavorite [

	presenter
		nameText: 'seaside';
		check: 'Favrepo'.
	self deny: presenter canAccept
]

{ #category : 'tests' }
FRGroupPresenterTest >> testCannotTakeTheNameOfAnotherGroup [

	application groupStore add: (FRGroup name: 'Dev' members: #( 'Favrepo' )).
	presenter
		nameText: 'DEV';
		check: 'Seaside'.
	self deny: presenter canAccept
]

{ #category : 'tests' }
FRGroupPresenterTest >> testCheckedNamesAreTheMembersInListOrder [

	presenter
		check: 'Seaside';
		check: 'Favrepo'.
	self assert: presenter memberNames equals: #( 'Favrepo' 'Seaside' )
]

{ #category : 'tests' }
FRGroupPresenterTest >> testDownMovesTheSelectedName [

	presenter
		check: 'Seaside';
		check: 'Favrepo'.
	presenter select: 'Favrepo'.
	presenter moveSelectedBy: 1.
	presenter moveSelectedBy: 1.
	self assert: presenter names equals: #( 'Roassal' 'Seaside' 'Favrepo' ).
	self assert: presenter memberNames equals: #( 'Seaside' 'Favrepo' )
]

{ #category : 'tests' }
FRGroupPresenterTest >> testEditingCanKeepItsNameAndReplacesTheGroup [

	| group |
	group := application groupStore add: (FRGroup name: 'Dev' members: #( 'Seaside' )).
	presenter beEditing: group.
	presenter check: 'Roassal'.
	self assert: presenter canAccept.
	presenter accept.
	self
		assert: (application groupStore groups collect: [ :each | each memberNames ] as: Array)
		equals: #( #( 'Seaside' 'Roassal' ) )
]

{ #category : 'tests' }
FRGroupPresenterTest >> testEditingShowsTheMembersFirstInTheirOrder [

	| group |
	group := application groupStore add: (FRGroup name: 'Dev' members: #( 'Seaside' 'Ghost' 'Favrepo' )).
	presenter beEditing: group.
	self assert: presenter names equals: #( 'Seaside' 'Ghost' 'Favrepo' 'Roassal' ).
	self assert: presenter memberNames equals: #( 'Seaside' 'Ghost' 'Favrepo' )
]

{ #category : 'tests' }
FRGroupPresenterTest >> testListsTheFavoritesUnchecked [

	self assert: presenter names equals: #( 'Favrepo' 'Roassal' 'Seaside' ).
	self assert: presenter memberNames isEmpty
]

{ #category : 'tests' }
FRGroupPresenterTest >> testRenamingAFavoriteRenamesItInTheGroups [

	| dialog |
	application groupStore add: (FRGroup name: 'Dev' members: #( 'Seaside' )).
	dialog := application instantiate: FRAddFavoritePresenter.
	dialog beEditing: (store favoriteNamed: 'Seaside' ifNone: [ nil ]).
	dialog nameText: 'Seaside3'.
	dialog accept.
	self assert: (application groupStore groupNamed: 'Dev' ifNone: [ nil ]) memberNames equals: #( 'Seaside3' )
]

{ #category : 'tests' }
FRGroupPresenterTest >> testUpStopsAtTheTop [

	presenter select: 'Favrepo'.
	presenter moveSelectedBy: -1.
	self assert: presenter names first equals: 'Favrepo'
]
