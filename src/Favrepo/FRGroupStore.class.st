"
I keep the groups of favorites in a STON file next to the favorites file (iceberg-favorite-groups.ston), so the favorites file stays readable by Favrepo versions without groups.

I read the file again on each access and write it on each change. I keep the groups in their file order, and keep member names in step when a favorite is renamed or removed.

	(FRGroupStore nextTo: FRFavoriteStore default file) groups
"
Class {
	#name : 'FRGroupStore',
	#superclass : 'Object',
	#instVars : [
		'file'
	],
	#category : 'Favrepo',
	#package : 'Favrepo'
}

{ #category : 'accessing' }
FRGroupStore class >> fileName [

	^ 'iceberg-favorite-groups.ston'
]

{ #category : 'instance creation' }
FRGroupStore class >> nextTo: aFavoritesFile [
	"The store whose file sits in the folder of aFavoritesFile."

	^ self on: aFavoritesFile asFileReference parent / self fileName
]

{ #category : 'instance creation' }
FRGroupStore class >> on: aFileReference [

	^ self new
		  setFile: aFileReference asFileReference;
		  yourself
]

{ #category : 'updating' }
FRGroupStore >> add: aGroup [
	"Add aGroup at the end and write the file; raise FRDuplicateFavoriteError when its name is taken."

	| groups |
	groups := self readGroups.
	self ensureNoneIn: groups isSameAs: aGroup.
	self writeGroups: (groups copyWith: aGroup).
	^ aGroup
]

{ #category : 'private' }
FRGroupStore >> ensureNoneIn: someGroups isSameAs: aGroup [

	someGroups detect: [ :each | each isSameAs: aGroup ] ifFound: [ :existing | FRDuplicateFavoriteError signalFor: existing ]
]

{ #category : 'accessing' }
FRGroupStore >> file [

	^ file
]

{ #category : 'accessing' }
FRGroupStore >> groupNamed: aString ifNone: aBlock [

	^ self readGroups detect: [ :each | each hasName: aString ] ifNone: aBlock
]

{ #category : 'accessing' }
FRGroupStore >> groups [
	"Read the file again and answer its groups in file order."

	^ self readGroups asArray
]

{ #category : 'accessing' }
FRGroupStore >> groupsIncludingMemberNamed: aString [

	^ (self readGroups select: [ :each | each includesMemberNamed: aString ]) asArray
]

{ #category : 'private' }
FRGroupStore >> readGroups [

	file exists ifFalse: [ ^ OrderedCollection new ].
	^ (STON fromString: file contents) asOrderedCollection collect: [ :each | FRGroup fromDictionary: each ]
]

{ #category : 'updating' }
FRGroupStore >> remove: aGroup [

	self writeGroups: (self readGroups reject: [ :each | each isSameAs: aGroup ])
]

{ #category : 'updating' }
FRGroupStore >> removeMember: aString [
	"A favorite was removed: take it out of every group, writing the file only when one changes."

	(self groupsIncludingMemberNamed: aString) ifEmpty: [ ^ self ].
	self writeGroups: (self readGroups collect: [ :each | each withoutMemberNamed: aString ])
]

{ #category : 'updating' }
FRGroupStore >> renameMember: oldName to: newName [
	"A favorite was renamed: rename it in every group, writing the file only when one changes."

	(oldName sameAs: newName) ifTrue: [ ^ self ].
	(self groupsIncludingMemberNamed: oldName) ifEmpty: [ ^ self ].
	self writeGroups: (self readGroups collect: [ :each | each withMemberRenamed: oldName to: newName ])
]

{ #category : 'updating' }
FRGroupStore >> replace: oldGroup with: newGroup [
	"Put newGroup where oldGroup was and write the file; the new name must not belong to another group."

	| groups |
	groups := self readGroups.
	self ensureNoneIn: (groups reject: [ :each | each isSameAs: oldGroup ]) isSameAs: newGroup.
	self writeGroups: (groups collect: [ :each |
		 (each isSameAs: oldGroup)
			 ifTrue: [ newGroup ]
			 ifFalse: [ each ] ]).
	^ newGroup
]

{ #category : 'initialization' }
FRGroupStore >> setFile: aFileReference [

	file := aFileReference
]

{ #category : 'private' }
FRGroupStore >> writeGroups: someGroups [

	file parent ensureCreateDirectory.
	file ensureDelete.
	file writeStreamDo: [ :stream | STON put: (someGroups collect: [ :each | each asDictionary ] as: Array) onStreamPretty: stream ]
]
