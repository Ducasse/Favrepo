"
I check how `FRUpstreamFinder` makes a favorite of a project the image was loaded from, which is how a repository without URL can become a group member.

## Design Rationale

- My finders are given their known URLs (`FRUpstreamFinder class>>knownUrls:`), so I depend neither on what the image loaded nor on GitHub.
"
Class {
	#name : 'FRUpstreamFinderTest',
	#superclass : 'TestCase',
	#category : 'Favrepo-Tests',
	#package : 'Favrepo-Tests'
}

{ #category : 'tests' }
FRUpstreamFinderTest >> testFavoriteForProjectNamedTakesUrlAndVersion [

	| favorite |
	favorite := (FRUpstreamFinder knownUrls: #( 'github://pharo-spec/Spec:v2.0.6/src' )) favoriteForProjectNamed: 'Spec'.
	self assert: favorite url equals: 'git@github.com:pharo-spec/Spec.git'.
	self assert: favorite branch equals: 'v2.0.6'
]

{ #category : 'tests' }
FRUpstreamFinderTest >> testFavoriteForProjectWithoutVersionTakesDefaultBranch [

	| favorite |
	favorite := (FRUpstreamFinder knownUrls: #( 'https://github.com/pharo-project/pharo.git' )) favoriteForProjectNamed: 'pharo'.
	self assert: favorite branch equals: FRFavorite defaultBranch
]

{ #category : 'tests' }
FRUpstreamFinderTest >> testFavoriteForUnknownProjectIsNil [

	self assert: ((FRUpstreamFinder knownUrls: #( 'github://pharo-spec/Spec:v2.0.6/src' )) favoriteForProjectNamed: 'Roassal') isNil
]
