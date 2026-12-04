"
Baseline for SigmaDebuggerExtension. Declares ChatPharo (AIChatPharo) as its dependency.
"
Class {
	#name : 'BaselineOfSigmaDebuggerExtension',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfSigmaDebuggerExtension',
	#package : 'BaselineOfSigmaDebuggerExtension'
}

{ #category : 'baselines' }
BaselineOfSigmaDebuggerExtension >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec baseline: 'AIChatPharo' with: [ spec repository: 'github://pharo-llm/chatpharo:main/src' ].
			spec package: 'SigmaDebuggerExtension' with: [ spec requires: #( 'AIChatPharo' ) ] ]
]
