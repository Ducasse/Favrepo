"
I check that FRGroupStore keeps groups in file order in their own file, and keeps member names in step when a favorite is renamed or removed.
"
Class {
	#name : 'FRGroupStoreTest',
	#superclass : 'TestCase',
	#instVars : [
		'store'
	],
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'running' }
FRGroupStoreTest >> setUp [

	super setUp.
	store := FRGroupStore nextTo: FileSystem memory root / 'prefs' / 'iceberg-favorites.ston'
]

{ #category : 'helpers' }
FRGroupStoreTest >> storedNames [

	^ store groups collect: [ :each | each name ] as: Array
]

{ #category : 'tests' }
FRGroupStoreTest >> testAddingTheSameNameTwiceRaisesError [

	store add: (FRGroup name: 'Dev' members: #( 'a' )).
	self should: [ store add: (FRGroup name: 'DEV' members: #( 'b' )) ] raise: FRDuplicateFavoriteError
]

{ #category : 'tests' }
FRGroupStoreTest >> testFileSitsNextToTheFavoritesFile [

	self assert: store file basename equals: 'iceberg-favorite-groups.ston'.
	self assert: store file parent basename equals: 'prefs'
]

{ #category : 'tests' }
FRGroupStoreTest >> testGroupsIncludingMemberNamed [

	store add: (FRGroup name: 'Dev' members: #( 'Pharo' 'spec' )).
	store add: (FRGroup name: 'UI' members: #( 'Toplo' )).
	self assert: ((store groupsIncludingMemberNamed: 'pharo') collect: [ :each | each name ]) equals: #( 'Dev' )
]

{ #category : 'tests' }
FRGroupStoreTest >> testGroupsKeepTheFileOrder [

	store add: (FRGroup name: 'Zeta' members: #( 'a' )).
	store add: (FRGroup name: 'Alpha' members: #( 'b' )).
	self assert: self storedNames equals: #( 'Zeta' 'Alpha' )
]

{ #category : 'tests' }
FRGroupStoreTest >> testMembersRoundTripInOrder [

	store add: (FRGroup name: 'Dev' members: #( 'Pharo' 'spec' 'NewTools' )).
	self assert: (store groupNamed: 'dev' ifNone: [ nil ]) memberNames equals: #( 'Pharo' 'spec' 'NewTools' )
]

{ #category : 'tests' }
FRGroupStoreTest >> testNoFileMeansNoGroups [

	self assert: store groups isEmpty
]

{ #category : 'tests' }
FRGroupStoreTest >> testRemove [

	| dev |
	dev := store add: (FRGroup name: 'Dev' members: #( 'a' )).
	store add: (FRGroup name: 'Other' members: #( 'a' )).
	store remove: dev.
	self assert: self storedNames equals: #( 'Other' )
]

{ #category : 'tests' }
FRGroupStoreTest >> testRemoveMemberTakesItOutOfEveryGroup [

	store add: (FRGroup name: 'Dev' members: #( 'Pharo' 'spec' )).
	store add: (FRGroup name: 'UI' members: #( 'spec' 'Toplo' )).
	store removeMember: 'SPEC'.
	self assert: (store groups collect: [ :each | each memberNames ] as: Array) equals: #( #( 'Pharo' ) #( 'Toplo' ) )
]

{ #category : 'tests' }
FRGroupStoreTest >> testRenameMemberRenamesItInEveryGroup [

	store add: (FRGroup name: 'Dev' members: #( 'Pharo' 'spec' )).
	store add: (FRGroup name: 'UI' members: #( 'spec' 'Toplo' )).
	store renameMember: 'spec' to: 'Spec2'.
	self
		assert: (store groups collect: [ :each | each memberNames ] as: Array)
		equals: #( #( 'Pharo' 'Spec2' ) #( 'Spec2' 'Toplo' ) )
]

{ #category : 'tests' }
FRGroupStoreTest >> testReplaceKeepsThePlace [

	| dev |
	dev := store add: (FRGroup name: 'Dev' members: #( 'a' )).
	store add: (FRGroup name: 'Other' members: #( 'b' )).
	store replace: dev with: (FRGroup name: 'Work' members: #( 'a' 'c' )).
	self assert: self storedNames equals: #( 'Work' 'Other' )
]
