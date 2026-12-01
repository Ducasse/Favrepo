"
I check how a FRGroup finds its members among the favorites and how it is written to the groups file.
"
Class {
	#name : 'FRGroupTest',
	#superclass : 'TestCase',
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'helpers' }
FRGroupTest >> favorites [

	^ {
		  (FRFavorite url: 'https://github.com/pharo-spec/Spec' name: 'spec' branch: nil).
		  (FRFavorite url: 'https://github.com/pharo-project/pharo' name: 'Pharo' branch: nil) }
]

{ #category : 'tests' }
FRGroupTest >> testDictionaryRoundTrip [

	| group |
	group := FRGroup fromDictionary: FRGroup instancePharoDev asDictionary.
	self assert: group name equals: 'Pharo dev'.
	self assert: group memberNames equals: #( 'Pharo' 'spec' 'NewTools' 'Iceberg' )
]

{ #category : 'tests' }
FRGroupTest >> testIsAGroup [

	self assert: FRGroup instancePharoDev isGroup.
	self deny: FRFavorite exampleMustache isGroup
]

{ #category : 'tests' }
FRGroupTest >> testMembersFollowTheGroupOrderAndSkipMissingNames [

	| group |
	group := FRGroup name: 'Dev' members: #( 'Pharo' 'Iceberg' 'Spec' ).
	self assert: ((group membersIn: self favorites) collect: [ :each | each name ]) equals: #( 'Pharo' 'spec' ).
	self assert: (group missingNamesIn: self favorites) equals: #( 'Iceberg' )
]

{ #category : 'tests' }
FRGroupTest >> testNamesAreTrimmed [

	| group |
	group := FRGroup name: ' Dev ' members: #( ' Pharo ' ).
	self assert: group name equals: 'Dev'.
	self assert: group memberNames equals: #( 'Pharo' )
]
