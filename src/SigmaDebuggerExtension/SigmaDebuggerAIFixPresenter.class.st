"
Debugger extension providing an AI help text area and Fix button to analyze exceptions and propose fixes.
"
Class {
	#name : 'SigmaDebuggerAIFixPresenter',
	#superclass : 'SpPresenter',
	#traits : 'TStDebuggerExtension',
	#classTraits : 'TStDebuggerExtension classTrait',
	#instVars : [
		'aiHelpField',
		'fixButton'
	],
	#category : 'SigmaDebuggerExtension',
	#package : 'SigmaDebuggerExtension'
}

{ #category : 'ai help' }
SigmaDebuggerAIFixPresenter >> aiPromptForException [

	| stack |
	stack := self debugger exception stackTraceString.
	^ String streamContents: [ :s |
			  s
				  nextPutAll: 'Analyze this Pharo error and respond briefly and directly (maximum 3-5 lines).';
				  cr;
				  nextPutAll: 'Include:';
				  cr;
				  nextPutAll: '1) What failed (likely cause).';
				  cr;
				  nextPutAll: '2) Which method/class to look in first (the most relevant one from the stack).';
				  cr;
				  nextPutAll: '3) A concrete hint about why it happened.';
				  cr;
				  nextPutAll: 'Do not propose long patches or extensive steps; only a short diagnosis.';
				  cr;
				  cr;
				  nextPutAll: 'STACKTRACE:';
				  cr;
				  nextPutAll: stack ]
]

{ #category : 'ai help' }
SigmaDebuggerAIFixPresenter >> askAIAboutException [
	"Send the AI prompt to the local LLM and show its answer in the AI help field.
	 The request runs in its own process so the debugger does not freeze while the model thinks."

	| prompt |
	self debugger ifNil: [ ^ self ].
	prompt := self aiPromptForException.

	[
		| answer success |
		success := true.
		answer := [ self newAIAgent getResponseForPrompt: prompt ]
			          on: Error
			          do: [ :error |
					          success := false.
					          self notifyLLMConnectionError: error messageText.
					          'Could not query the LLM: ' , error messageText asString ].
		(success and: [ answer asString trimBoth isEmpty ]) ifTrue: [ self notifyLLMCouldNotResolve ].
		self defer: [ aiHelpField text: answer ] ] forkNamed: 'SigmaDebugger AI help'
]

{ #category : 'ai help' }
SigmaDebuggerAIFixPresenter >> askAIFix [

	| previousAnswer prompt stack agent toolInfo |
	self debugger ifNil: [ ^ self ].
	previousAnswer := aiHelpField text.
	stack := self debugger exception stackTraceString.
	agent := self newAIAgent.
	toolInfo := String streamContents: [ :s |
			            agent tools do: [ :t |
					            | name desc |
					            name := (t respondsTo: #name)
						                    ifTrue: [ t name ]
						                    ifFalse: [ t printString ].
					            desc := (t respondsTo: #description)
						                    ifTrue: [ t description ]
						                    ifFalse: [ '' ].
					            s
						            nextPutAll: '- ';
						            nextPutAll: name asString;
						            nextPutAll: ': ';
						            nextPutAll: desc asString;
						            cr ] ].
	prompt := String streamContents: [ :s |
			          s
				          nextPutAll: 'Your task is to propose a fix for this error. Follow this strategy:';
				          cr;
				          nextPutAll:
					          '1) First, investigate by obtaining the source code of the most relevant methods highest up in the stack trace (start from the top/user-level frames, not low-level framework internals). Use the available tools (for example get_method_source, get_class_methods, get_class_definitions) to gather the code you need.';
				          cr;
				          nextPutAll:
					          '2) After you have the relevant source code, propose a fix by calling the propose_plan tool so the user can validate the plan before any changes are applied.';
				          cr;
				          cr;
				          nextPutAll: 'Mandatory rules:';
				          cr;
				          nextPutAll: '- Do not guess the fix without first inspecting the relevant method source from the stack.';
				          cr;
				          nextPutAll: '- You must end by calling propose_plan with a clear, concrete plan (always).';
				          cr;
				          nextPutAll: '- Do not modify code or apply fixes without the plan being validated by the user.';
				          cr;
				          nextPutAll:
					          '- In the plan include: likely cause, the most relevant method(s)/class(es) to inspect or change, proposed changes, and how to verify.';
				          cr;
				          nextPutAll:
					          '- If a tool call fails, recover (adjust arguments or try another tool) and still complete the investigation and submit a propose_plan.';
				          cr;
				          cr;
				          nextPutAll: 'Available tools:';
				          cr;
				          nextPutAll: toolInfo;
				          cr;
				          nextPutAll: 'Previous diagnosis:';
				          cr;
				          nextPutAll: previousAnswer asString;
				          cr;
				          cr;
				          nextPutAll: 'STACKTRACE:';
				          cr;
				          nextPutAll: stack ].

	[
		| answer success text unresolved |
		success := true.
		answer := [ agent getResponseForPrompt: prompt ]
			          on: Error
			          do: [ :error |
					          success := false.
					          self notifyLLMConnectionError: error messageText.
					          'Could not query the LLM: ' , error messageText asString ].
		text := answer asString.
		unresolved := text trimBoth isEmpty or: [
				              (text asLowercase includesSubstring: 'i am ready to assist') or: [
						              ((text asLowercase includesSubstring: 'propose_plan') not and: [
							               (text asLowercase includesSubstring: 'plan') not ]) and: [
							              (text asLowercase includesSubstring: 'could not query the llm') not ] ] ].
		(success and: [ unresolved ]) ifTrue: [ self notifyLLMCouldNotResolve ].
		self defer: [ aiHelpField text: answer ] ] forkNamed: 'SigmaDebugger AI fix'
]

{ #category : 'debugger extension' }
SigmaDebuggerAIFixPresenter >> debuggerExtensionToolName [

	^ 'Sigma AI Fix'
]

{ #category : 'layout' }
SigmaDebuggerAIFixPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: aiHelpField;
		  add: fixButton expand: false;
		  yourself
]

{ #category : 'initialization' }
SigmaDebuggerAIFixPresenter >> initializePresenters [

	aiHelpField := self newText.
	aiHelpField beWrapWord.
	aiHelpField text: 'Thinking...'.

	fixButton := self newButton
		             label: 'Fix';
		             icon: (self iconNamed: #smallUpdate);
		             action: [ self askAIFix ];
		             yourself.

	self askAIAboutException
]

{ #category : 'ai help' }
SigmaDebuggerAIFixPresenter >> newAIAgent [

	^ ChatPharoOllamaAgent autoConfigured ifNil: [ self error: 'Ollama is not available or has no models installed' ]
]

{ #category : 'ui' }
SigmaDebuggerAIFixPresenter >> notifyLLMConnectionError: anErrorMessage [

	self defer: [ GrowlMorph openWithLabel: 'Sigma AI Fix' contents: 'Could not connect to the LLM: ' , anErrorMessage asString ]
]

{ #category : 'ui' }
SigmaDebuggerAIFixPresenter >> notifyLLMCouldNotResolve [

	self defer: [
			GrowlMorph
				openWithLabel: 'Sigma AI Fix'
				contents: 'The LLM could not resolve the requested fix. Please try again or refine the request.' ]
]
