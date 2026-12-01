"
I am a named group of favorites, shown as one row of the favorites window. Cloning, loading or defining a bottom branch on me does it on each of my members, in my order.

I only know my members by name: each member is a favorite of the favorites file, which keeps its URL and branch. A name that is no favorite stays in me, shown as missing and skipped.

	FRGroup name: 'Pharo dev' members: #( 'Pharo' 'spec' 'NewTools' )
"
Class {
	#name : 'FRGroup',
	#superclass : 'Object',
	#instVars : [
		'name',
		'memberNames'
	],
	#category : 'Favrepo',
	#package : 'Favrepo'
}

{ #category : 'instance creation' }
FRGroup class >> fromDictionary: aDictionary [
	"Answer the group stored as aDictionary by the groups file."

	^ self name: (aDictionary at: 'name') members: (aDictionary at: 'members' ifAbsent: [ #(  ) ])
]

{ #category : 'examples' }
FRGroup class >> instancePharoDev [
	<sampleInstance>
	^ self name: 'Pharo dev' members: #( 'Pharo' 'spec' 'NewTools' 'Iceberg' )
]

{ #category : 'instance creation' }
FRGroup class >> name: aString members: someNames [

	^ self new
		  setName: aString members: someNames;
		  yourself
]

{ #category : 'converting' }
FRGroup >> asDictionary [
	"The plain form written to the groups file."

	^ Dictionary new
		  at: 'name' put: name;
		  at: 'members' put: memberNames;
		  yourself
]

{ #category : 'testing' }
FRGroup >> hasName: aString [
	"Names are compared ignoring case, as for favorites."

	^ name sameAs: aString
]

{ #category : 'testing' }
FRGroup >> includesMemberNamed: aString [

	^ memberNames anySatisfy: [ :each | each sameAs: aString ]
]

{ #category : 'testing' }
FRGroup >> isGroup [

	^ true
]

{ #category : 'testing' }
FRGroup >> isSameAs: aGroupOrFavorite [

	^ self hasName: aGroupOrFavorite name
]

{ #category : 'accessing' }
FRGroup >> memberNames [

	^ memberNames
]

{ #category : 'accessing' }
FRGroup >> membersIn: someFavorites [
	"My members found among someFavorites, in my order; missing names are left out."

	^ memberNames
		  collect: [ :each | someFavorites detect: [ :favorite | favorite hasName: each ] ifNone: [ nil ] ]
		  thenSelect: [ :each | each isNotNil ]
]

{ #category : 'accessing' }
FRGroup >> missingNamesIn: someFavorites [
	"My member names that are not the name of one of someFavorites."

	^ memberNames reject: [ :each | someFavorites anySatisfy: [ :favorite | favorite hasName: each ] ]
]

{ #category : 'accessing' }
FRGroup >> name [

	^ name
]

{ #category : 'printing' }
FRGroup >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'initialization' }
FRGroup >> setName: aString members: someNames [

	name := aString trimBoth.
	memberNames := someNames collect: [ :each | each trimBoth ] as: Array
]

{ #category : 'converting' }
FRGroup >> withMemberRenamed: oldName to: newName [

	^ self class name: name members: (memberNames collect: [ :each |
		   (each sameAs: oldName)
			   ifTrue: [ newName ]
			   ifFalse: [ each ] ])
]

{ #category : 'converting' }
FRGroup >> withoutMemberNamed: aString [

	^ self class name: name members: (memberNames reject: [ :each | each sameAs: aString ])
]
