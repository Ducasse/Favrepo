"
I am the favorites application for tests: I record failures, reports, notifications and the help (`lastFailure`, `lastReport`, `lastMessage`, `lastHelp`) instead of opening dialogs.

See `FRSpecTestCase >> #setUp`.
"
Class {
	#name : 'FRTestApplication',
	#superclass : 'FRApplication',
	#instVars : [
		'lastFailure',
		'lastReport',
		'lastMessage',
		'lastHelp',
		'kindToAdd',
		'lastQuestion',
		'confirmAnswer'
	],
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'dialogs' }
FRTestApplication >> chooseKindToAdd [
	"Answer the kind set by #kindToAdd:, a favorite by default, instead of asking."

	^ kindToAdd ifNil: [ #favorite ]
]

{ #category : 'dialogs' }
FRTestApplication >> confirm: aQuestion titled: aTitle [
	"Record the question and answer the answer set by #confirmAnswer:, yes by default."

	lastQuestion := aQuestion.
	^ confirmAnswer ifNil: [ true ]
]

{ #category : 'accessing' }
FRTestApplication >> confirmAnswer: aBoolean [

	confirmAnswer := aBoolean
]

{ #category : 'accessing' }
FRTestApplication >> kindToAdd: aSymbol [

	kindToAdd := aSymbol
]

{ #category : 'accessing' }
FRTestApplication >> lastFailure [

	^ lastFailure
]

{ #category : 'accessing' }
FRTestApplication >> lastHelp [

	^ lastHelp
]

{ #category : 'accessing' }
FRTestApplication >> lastMessage [

	^ lastMessage
]

{ #category : 'accessing' }
FRTestApplication >> lastQuestion [

	^ lastQuestion
]

{ #category : 'accessing' }
FRTestApplication >> lastReport [

	^ lastReport
]

{ #category : 'dialogs' }
FRTestApplication >> report: aString titled: aTitle [
	"Record the report instead of showing it."

	lastReport := aString
]

{ #category : 'dialogs' }
FRTestApplication >> reportFailure: aString titled: aTitle [
	"Record the failure instead of showing it."

	lastFailure := aString
]

{ #category : 'dialogs' }
FRTestApplication >> showHelp: aMicrodownString [
	"Record the help instead of opening it."

	lastHelp := aMicrodownString
]

{ #category : 'dialogs' }
FRTestApplication >> tell: aString [
	"Record the notification instead of showing it."

	lastMessage := aString
]
