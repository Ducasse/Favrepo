"
I keep the groups of favorites in a STON file next to the favorites file (iceberg-favorite-groups.ston), so the favorites file stays readable by Favrepo versions without groups.

I read the file again on each access and write it on each change. I keep the groups in their file order, and keep member names in step when a favorite is renamed or removed.

	(FRGroupStore for: FRFavoriteStore default) groups

I enforce the rules of a group when adding or replacing one: a name, at least one member, and a name no other group nor any favorite of my favorite store has.
"
Class {
	#name : 'FRGroupStore',
	#superclass : 'Object',
	#instVars : [
		'file',
		'favoriteStore'
	],
	#category : 'Favrepo',
	#package : 'Favrepo'
}

{ #category : 'accessing' }
FRGroupStore class >> fileName [

	^ 'iceberg-favorite-groups.ston'
]

{ #category : 'instance creation' }
FRGroupStore class >> for: aFavoriteStore [
	"The groups of the favorites of aFavoriteStore, kept in a file next to its file."

	^ self new
		  setFile: aFavoriteStore file parent / self fileName favoriteStore: aFavoriteStore;
		  yourself
]

{ #category : 'updating' }
FRGroupStore >> add: aGroup [
	"Add aGroup at the end and write the file. Raise FRError when aGroup has no name or no member, and FRDuplicateFavoriteError when its name is taken by a group or a favorite."

	| groups |
	groups := self readGroups.
	self ensureValid: aGroup among: groups.
	self writeGroups: (groups copyWith: aGroup).
	^ aGroup
]

{ #category : 'private' }
FRGroupStore >> ensureNoneIn: someGroups isSameAs: aGroup [

	someGroups detect: [ :each | each isSameAs: aGroup ] ifFound: [ :existing | FRDuplicateFavoriteError signalFor: existing ]
]

{ #category : 'private' }
FRGroupStore >> ensureValid: aGroup among: otherGroups [
	"The rules of a group: a name, at least one member, and a name no other group nor any favorite has, since they share the favorites window and its filter."

	aGroup name isEmpty ifTrue: [ FRError signal: 'A group needs a name' ].
	aGroup memberNames ifEmpty: [ FRError signal: ('The group {1} needs at least one member' format: { aGroup name }) ].
	self ensureNoneIn: otherGroups isSameAs: aGroup.
	favoriteStore ifNotNil: [ :favorites |
		(favorites favoriteNamed: aGroup name ifNone: [ nil ]) ifNotNil: [ :favorite | FRDuplicateFavoriteError signalFor: favorite ] ]
]

{ #category : 'accessing' }
FRGroupStore >> favoriteStore [

	^ favoriteStore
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
	"Put newGroup where oldGroup was and write the file, with the rules of #add:."

	| groups |
	groups := self readGroups.
	self ensureValid: newGroup among: (groups reject: [ :each | each isSameAs: oldGroup ]).
	self writeGroups: (groups collect: [ :each |
		 (each isSameAs: oldGroup)
			 ifTrue: [ newGroup ]
			 ifFalse: [ each ] ]).
	^ newGroup
]

{ #category : 'initialization' }
FRGroupStore >> setFile: aFileReference favoriteStore: aFavoriteStore [

	file := aFileReference.
	favoriteStore := aFavoriteStore
]

{ #category : 'private' }
FRGroupStore >> writeGroups: someGroups [

	file parent ensureCreateDirectory.
	file ensureDelete.
	file writeStreamDo: [ :stream | STON put: (someGroups collect: [ :each | each asDictionary ] as: Array) onStreamPretty: stream ]
]
