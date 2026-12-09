import Foundation

final class QuestionBank {
    static let shared = QuestionBank()
    
    private let allQuestions: [Question]
    
    private init() {
        self.allQuestions = [
            // ==========================================
            // MARK: - TECH COMMUNICATION & COLLABORATION (20 Questions)
            // ==========================================
            Question(
                text: "When conducting an asynchronous code review, what is the most constructive way to propose an architectural change?",
                options: [
                    "Leave a comment: 'This is wrong, rewrite it like I do.'",
                    "Approve the PR and secretly rewrite it in another PR later.",
                    "Explain the reasoning, cite relevant trade-offs or team standards, and suggest an alternative code snippet with an open question.",
                    "Reject the PR immediately without explanations to save review time."
                ],
                correctAnswerIndex: 2,
                explanation: "Constructive feedback focuses on the code rather than the author, provides clear rationale with trade-offs, and invites collaborative discussion.",
                category: .techCommunication,
                difficulty: .medium,
                hint: "Focus on rationale, trade-offs, and open collaboration."
            ),
            Question(
                text: "What is the primary purpose of an Architecture Decision Record (ADR) or RFC (Request for Comments) document?",
                options: [
                    "To assign individual blame if a system failure occurs in production",
                    "To document context, trade-offs, alternatives considered, and consensus for key architectural choices",
                    "To prevent junior developers from proposing code changes",
                    "To replace automated unit and integration tests"
                ],
                correctAnswerIndex: 1,
                explanation: "ADRs and RFCs capture institutional knowledge, context, options evaluated, and why specific technical decisions were made for current and future engineers.",
                category: .techCommunication,
                difficulty: .easy,
                hint: "Think about capturing context and trade-offs for future engineers."
            ),
            Question(
                text: "During a blameless post-mortem retrospective following a critical production outage, what should be the primary objective?",
                options: [
                    "Identify and reprimand the engineer who committed the faulty code",
                    "Understand systemic vulnerabilities, lack of safeguards, and define preventive action items",
                    "Decide which team member should lose deployment permissions",
                    "Keep the incident secret to avoid customer dissatisfaction"
                ],
                correctAnswerIndex: 1,
                explanation: "A blameless post-mortem assumes engineers had good intentions. It investigates systemic gaps, monitoring holes, and safeguards so the team can build resilience against human error.",
                category: .techCommunication,
                difficulty: .easy,
                hint: "Focus on systemic safeguards rather than individual fault."
            ),
            Question(
                text: "What does the communication principle BLUF (Bottom Line Up Front) advocate in technical writing?",
                options: [
                    "Putting the conclusion, critical ask, or key takeaway at the very beginning of an update or email",
                    "Hiding controversial technical risks in the appendix",
                    "Ending every technical doc with a summary paragraph",
                    "Using jargon to sound authoritative"
                ],
                correctAnswerIndex: 0,
                explanation: "BLUF ensures busy stakeholders and team members understand the core recommendation, decision, or status immediately before diving into supporting details.",
                category: .techCommunication,
                difficulty: .easy,
                hint: "Bottom Line Up Front puts key takeaways right at the top."
            ),
            Question(
                text: "When presenting a major technical refactor proposal to non-technical business stakeholders, how should the engineering lead frame the discussion?",
                options: [
                    "Focus exclusively on esoteric compiler flags and memory byte offsets",
                    "Translate technical debt into business impact: customer stability, release velocity, risk reduction, and developer productivity",
                    "Insist that business stakeholders have no say in technology choices",
                    "Threaten to quit if the refactor is not approved"
                ],
                correctAnswerIndex: 1,
                explanation: "Stakeholders prioritize business value. Linking technical debt remediation to reduced downtime, faster feature delivery, and lower operational risk enables effective alignment.",
                category: .techCommunication,
                difficulty: .medium,
                hint: "Connect engineering health to business velocity and reliability."
            ),
            Question(
                text: "In collaborative engineering culture, what does 'Disagree and Commit' mean for software teams?",
                options: [
                    "Pretending to agree in the meeting, but doing what you prefer later",
                    "Vigorously debating and voicing concerns during the decision phase, then fully supporting and executing the chosen path once decided",
                    "Refusing to implement a design until everyone has 100% unanimous agreement",
                    "Submitting a formal complaint whenever an architectural dispute arises"
                ],
                correctAnswerIndex: 1,
                explanation: "'Disagree and commit' encourages candid debate with data before a decision, but once leadership or team consensus chooses a direction, everyone commits fully to executing it.",
                category: .techCommunication,
                difficulty: .medium,
                hint: "Debate thoroughly before, execute united after."
            ),
            Question(
                text: "What is the industry best practice when writing a Git commit message for collaborative teams?",
                options: [
                    "Short, vague messages like 'fixed stuff' or 'wip'",
                    "An imperative summary line (<50 chars) describing WHAT changed, followed by a body explaining WHY the change was necessary",
                    "Pasting the entire code diff into the commit title",
                    "Writing the message only in emojis"
                ],
                correctAnswerIndex: 1,
                explanation: "A clear imperative subject (e.g. 'Fix race condition in user auth token refresh') followed by the rationale helps future developers during git blame and git bisect.",
                category: .techCommunication,
                difficulty: .easy,
                hint: "Imperative mood subject line + reasoning in the body."
            ),
            Question(
                text: "When a teammate requests your review on an unexpectedly large 3,000-line Pull Request, what is the most professional initial response?",
                options: [
                    "Skim it for 30 seconds and click 'Approve'",
                    "Politely discuss breaking the PR down into smaller, logical, reviewable PRs (stacked PRs) or scheduling a synchronous walkthrough",
                    "Leave 100 nitpick comments on formatting styles",
                    "Ignore the PR for two weeks until they ask again"
                ],
                correctAnswerIndex: 1,
                explanation: "Large PRs suffer from shallow reviews and high defect rates. Collaborating to break large work into smaller incremental PRs protects code quality and respects reviewer bandwidth.",
                category: .techCommunication,
                difficulty: .medium,
                hint: "Smaller incremental PRs yield higher review quality."
            ),
            Question(
                text: "What is an effective way to communicate a breaking API change to external API consumers?",
                options: [
                    "Deploy the breaking changes immediately without warnings",
                    "Provide clear deprecation notices in API responses, maintain semantic versioning, publish migration guides, and provide an overlap grace period",
                    "Send an encrypted email on the weekend",
                    "Delete old API endpoints and let consumers figure it out when their requests fail"
                ],
                correctAnswerIndex: 1,
                explanation: "Graceful API evolution requires semantic versioning, deprecation headers/warnings, backwards-compatible grace periods, and clear migration guides.",
                category: .techCommunication,
                difficulty: .medium,
                hint: "Deprecation notices, versioning, and migration guidance."
            ),
            Question(
                text: "During a live high-severity production incident (P0/Sev-1), what is the primary role of an Incident Commander (IC)?",
                options: [
                    "Write and push the bug fix hotfix directly",
                    "Orchestrate communication, assign roles, eliminate distractions, and broadcast regular status updates to stakeholders",
                    "Answer random customer support emails one by one",
                    "Determine disciplinary actions for engineers on call"
                ],
                correctAnswerIndex: 1,
                explanation: "The Incident Commander coordinates triage, delegates tasks to subject matter experts, and ensures structured communication so engineers can focus on mitigation.",
                category: .techCommunication,
                difficulty: .hard,
                hint: "Coordinates communications and frees up engineers to fix."
            ),
            Question(
                text: "What is the primary operational difference between synchronous and asynchronous communication in engineering teams?",
                options: [
                    "Synchronous happens in real-time (calls, meetings), while asynchronous allows participants to respond on their own schedule (Slack, PRs, docs)",
                    "Synchronous is only for backend engineers, asynchronous is for frontend engineers",
                    "Asynchronous communication requires everyone to be in the same timezone",
                    "Synchronous communication is always better than asynchronous documentation"
                ],
                correctAnswerIndex: 0,
                explanation: "Synchronous communication occurs in real time (meetings, voice calls). Asynchronous communication (docs, RFCs, PR threads) preserves focus time and accommodates distributed teams across timezones.",
                category: .techCommunication,
                difficulty: .easy,
                hint: "Real-time vs self-paced across timezones."
            ),
            Question(
                text: "In software architecture, what does Conway's Law famously observe about organization communication?",
                options: [
                    "Every bug found in production costs 10x more to fix",
                    "Organizations design systems that mirror the communication structures of the organization",
                    "Adding manpower to a late software project makes it later",
                    "The speed of microprocessors doubles every 18 months"
                ],
                correctAnswerIndex: 1,
                explanation: "Melvin Conway observed in 1967 that software system architectures inevitably copy the communication patterns and team boundaries of the organizations that create them.",
                category: .techCommunication,
                difficulty: .medium,
                hint: "System architectures mirror organizational communication lines."
            ),
            Question(
                text: "What is the recommended practice for handling 'Nitpicks' (small stylistic or optional suggestions) during a Pull Request review?",
                options: [
                    "Block the PR merge until every nitpick is implemented",
                    "Prefix the comment with 'Nit:' or 'Optional:' so the author knows it does not block the PR merge",
                    "Avoid mentioning improvements at all",
                    "Report the style variation to management"
                ],
                correctAnswerIndex: 1,
                explanation: "Labeling non-critical suggestions as 'Nit:' or 'Non-blocking:' communicates respect for the author's autonomy and prevents unnecessary blockers on shipping value.",
                category: .techCommunication,
                difficulty: .easy,
                hint: "Prefix as optional so it doesn't block ship."
            ),
            Question(
                text: "What is 'Rubber Duck Debugging' and how does it relate to technical communication?",
                options: [
                    "Testing code with toy hardware",
                    "Explaining your code and problem line-by-line in plain speech, which often reveals the bug through the act of articulating it",
                    "Using an AI assistant to write unit tests",
                    "Deploying code without running QA"
                ],
                correctAnswerIndex: 1,
                explanation: "Explaining problem logic out loud forces cognitive restructuring of assumptions, often revealing the flaw without requiring help from others.",
                category: .techCommunication,
                difficulty: .easy,
                hint: "Explaining aloud helps find hidden assumptions."
            ),
            Question(
                text: "When documenting an internal library or shared component, what is the most valuable piece of documentation for incoming developers?",
                options: [
                    "A copy of the author's resume",
                    "A clear 'Quick Start' guide with minimal working code examples and common use cases",
                    "A dump of git commit logs",
                    "A 50-page theoretical document with no code snippets"
                ],
                correctAnswerIndex: 1,
                explanation: "Developers learn fastest through working examples. A concise Quick Start showing copy-pasteable minimal examples accelerates onboarding and adoption.",
                category: .techCommunication,
                difficulty: .easy,
                hint: "A minimal working example and quick start."
            ),
            Question(
                text: "What is the best way to handle 'Scope Creep' requested midway through a sprint by a product stakeholder?",
                options: [
                    "Silently work unpaid overtime to cram in the extra features",
                    "Acknowledge the request, analyze the trade-offs, and communicate which existing sprint items must be descheduled or deferred to fit it",
                    "Shout at the stakeholder during daily standup",
                    "Accept the request without informing other team members"
                ],
                correctAnswerIndex: 1,
                explanation: "Scope changes require trade-off transparency (Iron Triangle: Scope, Time, Quality/Resources). Clear communication about what will be deferred preserves trust and quality.",
                category: .techCommunication,
                difficulty: .medium,
                hint: "Transparent trade-offs: if something enters, something gets deferred."
            ),
            Question(
                text: "What are the standard 5 sections typically found in an Architecture Decision Record (ADR)?",
                options: [
                    "Title, Status, Context, Decision, and Consequences",
                    "Author, Salary, Hardware serials, Office address, and Warranty",
                    "Compiler version, Raw hex dump, Git hash, Makefile, and Benchmark",
                    "Vendor list, Invoices, Customer names, Legal disclaimers, and NDA"
                ],
                correctAnswerIndex: 0,
                explanation: "A standard ADR captures the Title, Status (Accepted/Superceded), Context (the problem and constraints), Decision (what was chosen), and Consequences (positive and negative trade-offs).",
                category: .techCommunication,
                difficulty: .medium,
                hint: "Title, Status, Context, Decision, and Consequences."
            ),
            Question(
                text: "In constructive engineering discussions, what does the 'Chesterton's Fence' principle suggest before refactoring or removing legacy code?",
                options: [
                    "Delete any code older than 6 months immediately",
                    "Do not remove or alter an existing design or safeguard until you understand why it was put there in the first place",
                    "Always build your own custom framework from scratch",
                    "Every fence in an office must be painted green"
                ],
                correctAnswerIndex: 1,
                explanation: "Chesterton's Fence cautions that before dismantling an apparent oddity or legacy workaround, you must first investigate and understand the rationale that led to its creation.",
                category: .techCommunication,
                difficulty: .hard,
                hint: "Understand why it was built before tearing it down."
            ),
            Question(
                text: "When presenting technical architecture to an engineering organization, what is the C4 model used for?",
                options: [
                    "Testing explosive battery performance",
                    "Visualizing software architecture at 4 hierarchical zoom levels: Context, Containers, Components, and Code",
                    "Calculating cloud server pricing across 4 major regions",
                    "Categorizing cybersecurity CVE threats"
                ],
                correctAnswerIndex: 1,
                explanation: "The C4 model (Context, Containers, Components, Code) provides a hierarchical way to describe software architecture at different levels of abstraction for different audiences.",
                category: .techCommunication,
                difficulty: .hard,
                hint: "Context, Containers, Components, and Code."
            ),
            Question(
                text: "What is the purpose of an engineering 'Spike' in Agile development?",
                options: [
                    "An intentional surge in database connections to test failover",
                    "A time-boxed investigation designed to explore technical feasibility and reduce uncertainty for upcoming work",
                    "A punitive assignment given to developers who introduce regressions",
                    "A sudden rise in the company stock price"
                ],
                correctAnswerIndex: 1,
                explanation: "A Spike is a time-boxed research task that yields documentation, prototypes, and a clear recommendation to enable accurate planning of future user stories.",
                category: .techCommunication,
                difficulty: .medium,
                hint: "A time-boxed research task to de-risk technical uncertainty."
            ),

            // ==========================================
            // MARK: - iOS & SWIFT (15 Questions)
            // ==========================================
            Question(
                text: "Which property wrapper is used in SwiftUI to instantiate an observable model object whose lifecycle belongs to the View?",
                options: ["@ObservedObject", "@StateObject", "@EnvironmentObject", "@Binding"],
                correctAnswerIndex: 1,
                explanation: "@StateObject is designed to create and own the lifecycle of an observable object within a view, preventing it from being recreated during view redraws. @ObservedObject is used when the object is owned elsewhere.",
                category: .iosSwift,
                difficulty: .easy,
                hint: "Think about which wrapper creates and owns the object."
            ),
            Question(
                text: "In Swift, what kind of reference does the 'weak' keyword create to prevent retain cycles?",
                options: [
                    "A non-owning reference that is always an Optional and automatically resets to nil when deallocated",
                    "A reference with an incremented retain count",
                    "An unowned non-optional reference that crashes on access if deallocated",
                    "A static reference stored in the binary segment"
                ],
                correctAnswerIndex: 0,
                explanation: "A 'weak' reference in Swift is always optional and automatically becomes nil when the referenced instance is deallocated by Automatic Reference Counting (ARC).",
                category: .iosSwift,
                difficulty: .medium,
                hint: "It must be an optional var."
            ),
            Question(
                text: "What is the primary difference between a Struct and a Class in Swift?",
                options: [
                    "Structs support inheritance whereas Classes do not",
                    "Structs are Value Types stored typically on the stack, while Classes are Reference Types stored on the heap",
                    "Classes cannot conform to Protocols",
                    "Structs require explicit deinitializers"
                ],
                correctAnswerIndex: 1,
                explanation: "Structs in Swift are value types copied upon assignment or passing to functions. Classes are reference types where multiple variables can reference the same shared memory instance on the heap.",
                category: .iosSwift,
                difficulty: .easy,
                hint: "Value types vs Reference types."
            ),
            Question(
                text: "Which Swift concurrency mechanism protects mutable shared state from data races by ensuring isolated, serial access?",
                options: ["DispatchQueue.global()", "Actor", "TaskGroup", "NSLocking protocol"],
                correctAnswerIndex: 1,
                explanation: "Actors are reference types that protect their mutable state by ensuring that only one task can access that state at any given time, preventing data races at compile time.",
                category: .iosSwift,
                difficulty: .medium,
                hint: "Introduced in Swift 5.5 concurrency."
            ),
            Question(
                text: "What does the '@escaping' closure attribute indicate in Swift?",
                options: [
                    "The closure is guaranteed to run synchronously before the function returns",
                    "The closure is passed as an argument but outlives the function scope it was passed into",
                    "The closure cannot capture self",
                    "The closure executes in background thread automatically"
                ],
                correctAnswerIndex: 1,
                explanation: "An '@escaping' closure can be stored in an outside property or called asynchronously after the function that received it has already returned.",
                category: .iosSwift,
                difficulty: .hard,
                hint: "It outlives the caller function."
            ),
            Question(
                text: "Which SwiftUI modifier is recommended for fetching asynchronous data when a view appears and cancelling the task when the view disappears?",
                options: [".onAppear { ... }", ".task { ... }", ".onReceive(Timer) { ... }", ".onChange(of:) { ... }"],
                correctAnswerIndex: 1,
                explanation: "The .task modifier launches an asynchronous task when the view appears and automatically cancels the task if the view disappears before completion.",
                category: .iosSwift,
                difficulty: .easy,
                hint: "It takes an async block directly."
            ),
            Question(
                text: "What protocol does a Swift type need to conform to in order to be encoded to and decoded from JSON using JSONEncoder / JSONDecoder?",
                options: ["Serializable", "Codable", "Hashable", "Identifiable"],
                correctAnswerIndex: 1,
                explanation: "Codable is a type alias for Encodable and Decodable protocols, allowing Swift types to serialize and deserialize easily.",
                category: .iosSwift,
                difficulty: .easy,
                hint: "A combination of Encodable and Decodable."
            ),
            Question(
                text: "In ARC (Automatic Reference Counting), when is an instance deallocated from memory?",
                options: [
                    "When the Garbage Collector runs its periodic mark-and-sweep cycle",
                    "When its strong reference count drops to zero",
                    "When its weak reference count drops to zero",
                    "Only when the app is terminated"
                ],
                correctAnswerIndex: 1,
                explanation: "ARC deallocates an instance immediately as soon as there are zero strong references pointing to it.",
                category: .iosSwift,
                difficulty: .medium,
                hint: "Strong reference count is key."
            ),
            Question(
                text: "What is the purpose of the '@MainActor' attribute in Swift?",
                options: [
                    "To execute heavy background computation without blocking the GPU",
                    "To guarantee that a class, method, or property is always invoked on the main dispatch queue (UI thread)",
                    "To designate the initial scene of an iOS app",
                    "To allocate memory directly into VRAM"
                ],
                correctAnswerIndex: 1,
                explanation: "@MainActor ensures that marked code executes on the main thread, making UI mutations safe from data races.",
                category: .iosSwift,
                difficulty: .medium,
                hint: "Main thread synchronization for UI."
            ),
            Question(
                text: "What does the 'defer' statement do in Swift?",
                options: [
                    "Postpones function execution until the user taps a button",
                    "Executes a block of code immediately prior to the current execution scope exiting, regardless of how it exits",
                    "Cancels all pending async tasks",
                    "Delays network calls by a specified duration"
                ],
                correctAnswerIndex: 1,
                explanation: "A defer block runs whenever execution leaves the surrounding scope (e.g. through return, break, or thrown error), ideal for cleanup operations like closing file handles.",
                category: .iosSwift,
                difficulty: .medium,
                hint: "Runs right before leaving scope."
            ),
            Question(
                text: "What is the key advantage of Swift's 'Sendable' protocol in concurrent programming?",
                options: [
                    "It allows types to be transmitted over WebSocket networks",
                    "It indicates that a type is safe to transfer across concurrency boundaries without risk of data races",
                    "It compresses data before saving to disk",
                    "It enables Obj-C runtime introspection"
                ],
                correctAnswerIndex: 1,
                explanation: "Conforming to Sendable declares that values of this type can be safely passed across concurrent tasks or actor boundaries without race hazards.",
                category: .iosSwift,
                difficulty: .hard,
                hint: "Thread-safe data transfer across tasks."
            ),
            Question(
                text: "In SwiftUI, what is the role of the '@Environment' property wrapper?",
                options: [
                    "It reads values propagated down the view hierarchy (such as colorScheme, dismiss, horizontalSizeClass)",
                    "It accesses global system environment variables like PATH and HOME",
                    "It creates local database connections in CoreData",
                    "It sets up unit testing mocks"
                ],
                correctAnswerIndex: 0,
                explanation: "@Environment reads contextual system or app values provided by ancestors in the SwiftUI view tree.",
                category: .iosSwift,
                difficulty: .easy,
                hint: "Reads view hierarchy environment values."
            ),
            Question(
                text: "What happens when you force-unwrap a nil Optional using the exclamation mark (!) in Swift?",
                options: [
                    "The program logs a warning and returns an empty string",
                    "The program triggers a runtime crash (fatal error)",
                    "The optional is automatically replaced with its default initializer",
                    "The compiler generates a syntax error"
                ],
                correctAnswerIndex: 1,
                explanation: "Force-unwrapping a nil optional causes a runtime trap and crashes the application. Optional binding (if let or guard let) should be used instead.",
                category: .iosSwift,
                difficulty: .easy,
                hint: "Runtime fatal trap."
            ),
            Question(
                text: "What is an Opaque Return Type in Swift (e.g., 'some View')?",
                options: [
                    "A return type that hides the concrete type from callers while letting the compiler retain full type identity",
                    "A completely untyped pointer like void*",
                    "A return type that can only be an Optional",
                    "A generic type that changes dynamically at runtime"
                ],
                correctAnswerIndex: 0,
                explanation: "The 'some' keyword indicates an opaque return type: the function or computed property returns a specific concrete type conforming to the protocol, but the caller only sees the protocol interface.",
                category: .iosSwift,
                difficulty: .medium,
                hint: "Compiler knows exact type, caller only knows protocol."
            ),
            Question(
                text: "Which collection type in Swift guarantees unique elements and offers average O(1) membership testing?",
                options: ["Array", "Set", "Tuple", "OrderedDictionary"],
                correctAnswerIndex: 1,
                explanation: "A Swift Set requires its elements to conform to Hashable, ensuring uniqueness and allowing average O(1) insertion, deletion, and membership lookups.",
                category: .iosSwift,
                difficulty: .easy,
                hint: "Hashable elements with O(1) contains()."
            ),

            // ==========================================
            // MARK: - DATA STRUCTURES & ALGORITHMS (15 Questions)
            // ==========================================
            Question(
                text: "What is the average time complexity for searching a key in a well-balanced Binary Search Tree (BST) containing N elements?",
                options: ["O(1)", "O(log N)", "O(N)", "O(N log N)"],
                correctAnswerIndex: 1,
                explanation: "In a balanced binary search tree (such as an AVL or Red-Black tree), half of the remaining elements are eliminated at each comparison step, resulting in O(log N) search time.",
                category: .dataStructures,
                difficulty: .easy,
                hint: "Each step cuts the remaining search space in half."
            ),
            Question(
                text: "Which data structure operates on a Last-In, First-Out (LIFO) principle?",
                options: ["Queue", "Stack", "Linked List", "Min-Heap"],
                correctAnswerIndex: 1,
                explanation: "A Stack adds elements to the top (push) and removes elements from the top (pop), operating on a Last-In, First-Out (LIFO) order.",
                category: .dataStructures,
                difficulty: .easy,
                hint: "Think of a stack of plates."
            ),
            Question(
                text: "What is the worst-case time complexity of the standard QuickSort algorithm when a poor pivot is consistently chosen?",
                options: ["O(N log N)", "O(log N)", "O(N^2)", "O(N)"],
                correctAnswerIndex: 2,
                explanation: "When the selected pivot is always the smallest or largest element (such as sorting an already sorted array without randomized pivot selection), QuickSort degrades to O(N^2).",
                category: .dataStructures,
                difficulty: .medium,
                hint: "Quadratic time complexity."
            ),
            Question(
                text: "Which algorithm is typically used to find the shortest path from a starting node to all other nodes in a weighted graph with non-negative edge weights?",
                options: ["Dijkstra's Algorithm", "Depth-First Search (DFS)", "Kruskal's Algorithm", "Floyd-Warshall (only for trees)"],
                correctAnswerIndex: 0,
                explanation: "Dijkstra's algorithm uses a priority queue to greedily compute shortest paths from a single source node in weighted graphs with non-negative edge weights.",
                category: .dataStructures,
                difficulty: .medium,
                hint: "Famous Dutch computer scientist."
            ),
            Question(
                text: "What is the average-case time complexity of inserting an item into a Hash Map / Hash Table?",
                options: ["O(1)", "O(log N)", "O(N)", "O(N^2)"],
                correctAnswerIndex: 0,
                explanation: "With a good hash function and appropriate load factor balancing, hash table lookups and insertions operate in constant O(1) average time.",
                category: .dataStructures,
                difficulty: .easy,
                hint: "Constant time lookup."
            ),
            Question(
                text: "Which graph traversal technique explores all neighbor nodes at the present depth prior to moving on to nodes at the next depth level?",
                options: ["Depth-First Search (DFS)", "Breadth-First Search (BFS)", "Post-order Traversal", "Topological Sort"],
                correctAnswerIndex: 1,
                explanation: "Breadth-First Search (BFS) uses a queue to visit vertices level by level, ensuring all nodes at distance k are visited before distance k+1.",
                category: .dataStructures,
                difficulty: .medium,
                hint: "Visits breadth-wise before going deep."
            ),
            Question(
                text: "In a Min-Heap binary tree with N elements, where is the minimum value always guaranteed to reside?",
                options: ["At any leaf node", "At the root node (index 0)", "At the rightmost branch", "In the middle level"],
                correctAnswerIndex: 1,
                explanation: "In a Min-Heap, the heap property guarantees that every parent node is less than or equal to its children, placing the smallest element always at the root.",
                category: .dataStructures,
                difficulty: .easy,
                hint: "Topmost node of the tree."
            ),
            Question(
                text: "Which specialized tree data structure is optimal for autocomplete search and prefix string matching?",
                options: ["Trie (Prefix Tree)", "B-Tree", "Segment Tree", "Splay Tree"],
                correctAnswerIndex: 0,
                explanation: "A Trie stores strings character by character down edges, enabling O(L) search where L is string length, ideal for dictionary lookup and autocomplete prefix queries.",
                category: .dataStructures,
                difficulty: .medium,
                hint: "From re'trie'val."
            ),
            Question(
                text: "What is the time complexity of MergeSort in the worst case?",
                options: ["O(N log N)", "O(N^2)", "O(N)", "O(log N)"],
                correctAnswerIndex: 0,
                explanation: "MergeSort divides the array into halves recursively and merges them in linear time, guaranteeing O(N log N) worst-case time complexity.",
                category: .dataStructures,
                difficulty: .medium,
                hint: "Consistent divide-and-conquer bound."
            ),
            Question(
                text: "In Dynamic Programming, what two core properties must a problem have to be efficiently solvable via memoization or tabulation?",
                options: [
                    "Optimal Substructure and Overlapping Subproblems",
                    "Randomness and Independent Variables",
                    "Infinite Memory and Parallel Threads",
                    "Linear Equations and Sorting"
                ],
                correctAnswerIndex: 0,
                explanation: "Dynamic programming applies when the optimal solution can be constructed from optimal solutions to subproblems (optimal substructure) and those subproblems recur frequently (overlapping subproblems).",
                category: .dataStructures,
                difficulty: .hard,
                hint: "Optimal substructure and overlapping subproblems."
            ),
            Question(
                text: "What is the space complexity of Depth-First Search (DFS) on a tree of height H using recursive call stack?",
                options: ["O(H)", "O(N^2)", "O(1)", "O(N log N)"],
                correctAnswerIndex: 0,
                explanation: "DFS stores the current path from root to node on the call stack, requiring memory proportional to the tree height O(H).",
                category: .dataStructures,
                difficulty: .medium,
                hint: "Proportional to tree height."
            ),
            Question(
                text: "What technique is commonly used to detect a cycle in a singly linked list with O(1) auxiliary space?",
                options: ["Floyd's Tortoise and Hare algorithm (Two pointers)", "Breadth-First Search with a HashSet", "Binary Search", "Quicksort partition"],
                correctAnswerIndex: 0,
                explanation: "Floyd's algorithm uses a slow pointer moving 1 step and a fast pointer moving 2 steps. If a cycle exists, the fast pointer will catch up to the slow pointer.",
                category: .dataStructures,
                difficulty: .medium,
                hint: "Fast and slow pointer approach."
            ),
            Question(
                text: "In a Hash Table, what collision resolution strategy chains colliding keys into a linked list at the same bucket index?",
                options: ["Separate Chaining", "Linear Probing", "Quadratic Probing", "Double Hashing"],
                correctAnswerIndex: 0,
                explanation: "Separate Chaining stores multiple key-value pairs that hash to the same bucket in a linked list or small balanced tree.",
                category: .dataStructures,
                difficulty: .easy,
                hint: "Chaining colliding keys."
            ),
            Question(
                text: "What is the primary condition for performing a Binary Search on an array?",
                options: [
                    "The array elements must be strictly sorted",
                    "The array size must be a power of two",
                    "The array must contain only positive integers",
                    "The array must be stored on a SSD"
                ],
                correctAnswerIndex: 0,
                explanation: "Binary search requires monotonic sorted order so comparisons can reliably eliminate half of the remaining elements.",
                category: .dataStructures,
                difficulty: .easy,
                hint: "Sorted data is mandatory."
            ),
            Question(
                text: "Which algorithm finds the Minimum Spanning Tree (MST) of a connected undirected graph by greedily adding the lowest weight edge that does not form a cycle?",
                options: ["Kruskal's Algorithm", "A* Search", "Bellman-Ford", "Tarjan's SCC"],
                correctAnswerIndex: 0,
                explanation: "Kruskal's algorithm sorts all edges by weight and uses a Disjoint Set Union (DSU / Union-Find) structure to greedily add edges without forming cycles.",
                category: .dataStructures,
                difficulty: .hard,
                hint: "Uses Disjoint Set Union (DSU)."
            ),

            // ==========================================
            // MARK: - TECH & COMPUTER SCIENCE (15 Questions)
            // ==========================================
            Question(
                text: "What are the three steps in the standard TCP Three-Way Handshake used to establish a reliable connection?",
                options: [
                    "PING -> PONG -> ACK",
                    "SYN -> SYN-ACK -> ACK",
                    "HELLO -> READY -> CONNECT",
                    "REQ -> RES -> CONFIRM"
                ],
                correctAnswerIndex: 1,
                explanation: "The client sends a SYN packet, the server replies with SYN-ACK, and the client confirms with an ACK packet to establish a TCP session.",
                category: .generalTech,
                difficulty: .easy,
                hint: "SYN and ACK are the flags used."
            ),
            Question(
                text: "What HTTP status code represents 'Unauthorized' (authentication credentials missing or invalid)?",
                options: ["400 Bad Request", "401 Unauthorized", "403 Forbidden", "404 Not Found"],
                correctAnswerIndex: 1,
                explanation: "HTTP 401 Unauthorized indicates that the request requires user authentication credentials. 403 Forbidden means the server understands the caller's identity but denies access.",
                category: .generalTech,
                difficulty: .easy,
                hint: "Starts with 401."
            ),
            Question(
                text: "What is the primary difference between a Process and a Thread in modern operating systems?",
                options: [
                    "Processes share the same virtual address space, while threads have isolated memory spaces",
                    "Threads within the same process share memory address space and resources, while processes have separate isolated address spaces",
                    "A process cannot have more than one thread",
                    "Threads are managed strictly by hardware, processes by software"
                ],
                correctAnswerIndex: 1,
                explanation: "Processes run in isolated address spaces managed by the OS kernel. Multiple threads within a single process share the process's heap, global variables, and open file handles, but have their own call stacks.",
                category: .generalTech,
                difficulty: .medium,
                hint: "Shared address space vs isolated address space."
            ),
            Question(
                text: "Which layer of the CPU memory hierarchy is fastest and closest to the processing core?",
                options: ["DRAM (RAM)", "L1 Cache", "L3 Cache", "NVMe SSD"],
                correctAnswerIndex: 1,
                explanation: "L1 Cache is integrated directly onto each CPU core and operates with sub-nanosecond latency, making it the fastest memory tier aside from internal registers.",
                category: .generalTech,
                difficulty: .medium,
                hint: "Level 1 cache."
            ),
            Question(
                text: "What does DNS (Domain Name System) primarily do on the internet?",
                options: [
                    "Encrypts network traffic using TLS certificates",
                    "Translates human-readable domain names (e.g. apple.com) into numerical IP addresses",
                    "Compacts HTML and CSS files for faster delivery",
                    "Routes physical fiber-optic signals between ISP backbones"
                ],
                correctAnswerIndex: 1,
                explanation: "DNS acts as the phonebook of the internet, resolving human-friendly names (like google.com) into machine-routable IP addresses (like 142.250.190.46).",
                category: .generalTech,
                difficulty: .easy,
                hint: "Phonebook of the web."
            ),
            Question(
                text: "What is a Deadlock in concurrent programming?",
                options: [
                    "A thread running an infinite while loop",
                    "A situation where two or more processes are blocked forever, each waiting for a lock held by the other",
                    "A memory leak that exhausts the system heap",
                    "A crash resulting from accessing a null pointer"
                ],
                correctAnswerIndex: 1,
                explanation: "Deadlock occurs when concurrent threads hold locks and wait for other threads to release their locks in a circular dependency, freezing execution indefinitely.",
                category: .generalTech,
                difficulty: .medium,
                hint: "Mutual waiting cycle."
            ),
            Question(
                text: "What is the key difference between asymmetric encryption (public-key) and symmetric encryption?",
                options: [
                    "Symmetric encryption uses the same key for encryption and decryption, while asymmetric uses a mathematically paired public and private key",
                    "Asymmetric encryption is 1000x faster than symmetric encryption",
                    "Symmetric encryption is only used for audio files",
                    "Asymmetric encryption does not require keys"
                ],
                correctAnswerIndex: 0,
                explanation: "Symmetric algorithms (like AES) use one shared secret key. Asymmetric algorithms (like RSA, ECC) use a public key to encrypt and a private key to decrypt.",
                category: .generalTech,
                difficulty: .medium,
                hint: "Shared key vs public/private pair."
            ),
            Question(
                text: "In Git, what does 'git rebase' do compared to 'git merge'?",
                options: [
                    "Rebase replays commits on top of another base branch creating a linear history, whereas merge creates a merge commit preserving parallel branch topology",
                    "Rebase deletes the commit history permanently",
                    "Merge is only for remote repositories",
                    "Rebase converts binary files to text"
                ],
                correctAnswerIndex: 0,
                explanation: "Rebase reapplies commits one by one onto the tip of another branch to keep project history linear, while merge preserves original timestamps and branch ancestry with a join commit.",
                category: .generalTech,
                difficulty: .medium,
                hint: "Linear history vs merge commit."
            ),
            Question(
                text: "What is the primary function of an OS Kernel?",
                options: [
                    "To act as the core interface between computer hardware and software applications, managing CPU, memory, and I/O",
                    "To render web pages in the browser",
                    "To provide an email client",
                    "To clean physical cooling fans"
                ],
                correctAnswerIndex: 0,
                explanation: "The kernel is the foundational core of the OS that executes with high CPU privilege (ring 0) to manage processes, physical memory, device drivers, and system calls.",
                category: .generalTech,
                difficulty: .easy,
                hint: "Core manager of hardware resources."
            ),
            Question(
                text: "What is the difference between TCP and UDP transport layer protocols?",
                options: [
                    "TCP provides reliable, ordered, error-checked packet delivery with connection handshake, while UDP provides fast, connectionless, best-effort delivery without guaranteed ordering",
                    "UDP is encrypted by default, TCP is plain text",
                    "TCP only works over Wi-Fi, UDP works over cellular",
                    "UDP limits message sizes to 8 bytes"
                ],
                correctAnswerIndex: 0,
                explanation: "TCP guarantees delivery and ordering via retransmissions and windowing (used for HTTP, SSH). UDP minimizes latency with zero connection overhead (used for video streaming, gaming).",
                category: .generalTech,
                difficulty: .easy,
                hint: "Connection-oriented reliable vs connectionless lightweight."
            ),
            Question(
                text: "In Docker containerization, how do containers differ from traditional Virtual Machines (VMs)?",
                options: [
                    "Containers share the host operating system kernel and isolate processes in user space, while VMs run full guest operating systems on a hypervisor",
                    "VMs are always faster to start than containers",
                    "Containers cannot run Linux",
                    "Containers require physical CPU chips per container"
                ],
                correctAnswerIndex: 0,
                explanation: "Containers share the host kernel via cgroups and namespaces, making them lightweight and rapid to boot compared to heavy VMs running hypervisors with duplicate OS kernels.",
                category: .generalTech,
                difficulty: .medium,
                hint: "Shared host kernel vs full guest OS."
            ),
            Question(
                text: "What is a Race Condition in multithreaded systems?",
                options: [
                    "When two threads execute simultaneously and the outcome depends on non-deterministic timing or interleaving",
                    "When CPU clock speed exceeds motherboard rating",
                    "When network packets arrive before the SYN packet",
                    "A contest between benchmark tools"
                ],
                correctAnswerIndex: 0,
                explanation: "A race condition occurs when concurrent threads access and mutate shared state without synchronization, yielding erratic and unpredictable bugs.",
                category: .generalTech,
                difficulty: .medium,
                hint: "Unsynchronized concurrent access."
            ),
            Question(
                text: "What does RAID 1 provide in disk storage systems?",
                options: [
                    "Disk Mirroring (exact copy of data written to two or more disks for redundancy)",
                    "Disk Striping without parity for maximum speed",
                    "Data compression only",
                    "Cloud replication across AWS regions"
                ],
                correctAnswerIndex: 0,
                explanation: "RAID 1 creates an identical mirror copy of all data across two drives, ensuring survival if one drive suffers physical failure.",
                category: .generalTech,
                difficulty: .easy,
                hint: "Mirroring for fault tolerance."
            ),
            Question(
                text: "What is the primary role of a CI/CD pipeline (Continuous Integration / Continuous Deployment)?",
                options: [
                    "Automating code building, testing, linting, and automated delivery to staging/production environments",
                    "Writing business logic automatically without developers",
                    "Billing customer credit cards",
                    "Formatting hard drives before each deployment"
                ],
                correctAnswerIndex: 0,
                explanation: "CI/CD automates quality checks (linting, testing, security scans) and deployment workflows, ensuring fast feedback loops and safe releases.",
                category: .generalTech,
                difficulty: .easy,
                hint: "Automated test, build, and deploy."
            ),
            Question(
                text: "What does the ACID acronym stand for in database transaction management?",
                options: [
                    "Atomicity, Consistency, Isolation, Durability",
                    "Availability, Computation, Indexing, Delivery",
                    "Asynchronous, Concurrent, Immutable, Distributed",
                    "Authentication, Certification, Integrity, Decryption"
                ],
                correctAnswerIndex: 0,
                explanation: "ACID guarantees that database transactions are executed reliably: all-or-nothing (Atomicity), valid state transitions (Consistency), serializable visibility (Isolation), and permanent writes (Durability).",
                category: .generalTech,
                difficulty: .medium,
                hint: "Atomicity, Consistency, Isolation, Durability."
            ),

            // ==========================================
            // MARK: - CLOUD & WEB ARCHITECTURE (15 Questions)
            // ==========================================
            Question(
                text: "Which HTTP method is defined by REST standards to be idempotent and used to replace an entire resource entity?",
                options: ["POST", "PUT", "PATCH", "CONNECT"],
                correctAnswerIndex: 1,
                explanation: "PUT is idempotent: calling PUT multiple times with the exact same request body produces the identical server state. POST is not idempotent.",
                category: .webArchitecture,
                difficulty: .medium,
                hint: "Starts with P and replaces the full resource."
            ),
            Question(
                text: "What are the three parts of a JSON Web Token (JWT) separated by periods?",
                options: [
                    "Header.Payload.Signature",
                    "Username.Password.Token",
                    "Key.Value.Salt",
                    "Host.Path.Checksum"
                ],
                correctAnswerIndex: 0,
                explanation: "A JWT comprises three base64url-encoded parts: the Header (algorithm & token type), Payload (claims/data), and Signature (tamper verification).",
                category: .webArchitecture,
                difficulty: .easy,
                hint: "Header, then data claims, then cryptographic verification."
            ),
            Question(
                text: "What is the primary benefit of deploying a Content Delivery Network (CDN)?",
                options: [
                    "To generate dynamic database queries",
                    "To cache static assets at edge servers geographically close to end users, reducing latency and origin load",
                    "To replace SSL/TLS certificates with plain text",
                    "To execute heavy server-side background cron jobs"
                ],
                correctAnswerIndex: 1,
                explanation: "CDNs store cached copies of static assets (images, videos, scripts) on geographically distributed edge servers near users to dramatically decrease round-trip latency.",
                category: .webArchitecture,
                difficulty: .easy,
                hint: "Caches assets close to users."
            ),
            Question(
                text: "In distributed database theory, what does the CAP Theorem state?",
                options: [
                    "A database can guarantee Consistency, Availability, and Partition Tolerance simultaneously at all times",
                    "A distributed data store can simultaneously provide at most two out of three: Consistency, Availability, and Partition Tolerance",
                    "Caching always prevents performance degradation",
                    "Authentication, Permissions, and Certificates are mandatory"
                ],
                correctAnswerIndex: 1,
                explanation: "The CAP Theorem (Eric Brewer) proves that under a network partition, a distributed system must choose between Consistency (all nodes see same data) or Availability (every request gets a response).",
                category: .webArchitecture,
                difficulty: .hard,
                hint: "Pick any two out of three."
            ),
            Question(
                text: "What is Horizontal Scaling in cloud infrastructure?",
                options: [
                    "Upgrading a single virtual machine with more CPU cores and RAM",
                    "Adding more machine instances to distribute the traffic load across a cluster",
                    "Switching from SSD storage to NVMe storage",
                    "Replacing relational SQL with document storage"
                ],
                correctAnswerIndex: 1,
                explanation: "Horizontal scaling (scaling out) involves adding more server instances to a cluster behind a load balancer, as opposed to vertical scaling (scaling up) which upgrades a single server.",
                category: .webArchitecture,
                difficulty: .easy,
                hint: "Scale out vs Scale up."
            ),
            Question(
                text: "Which caching strategy writes data to the cache and the underlying database at the exact same time before confirming success?",
                options: ["Cache-Aside", "Write-Through", "Write-Behind (Write-Back)", "Refresh-Ahead"],
                correctAnswerIndex: 1,
                explanation: "In Write-Through caching, data is written synchronously to both the cache and the backing store, ensuring high consistency at the expense of higher write latency.",
                category: .webArchitecture,
                difficulty: .medium,
                hint: "Writes through to storage immediately."
            ),
            Question(
                text: "What design pattern prevents an application from repeatedly executing an operation that is likely to fail (such as a dying microservice)?",
                options: ["Circuit Breaker Pattern", "Singleton Pattern", "Factory Method", "Observer Pattern"],
                correctAnswerIndex: 0,
                explanation: "The Circuit Breaker pattern monitors calls to a failing remote service and trips open to fail-fast immediately, preventing cascading exhaustion of thread pools.",
                category: .webArchitecture,
                difficulty: .medium,
                hint: "Like an electrical fuse."
            ),
            Question(
                text: "What is the primary difference between WebSockets and standard HTTP/1.1 request-response?",
                options: [
                    "WebSockets establish a persistent, full-duplex, bidirectional communication channel over a single TCP connection",
                    "WebSockets only allow server-to-client communication",
                    "HTTP/1.1 requires UDP",
                    "WebSockets cannot transfer text data"
                ],
                correctAnswerIndex: 0,
                explanation: "WebSockets upgrade an HTTP connection to a long-lived bidirectional socket, allowing server and client to send real-time events with minimal header overhead.",
                category: .webArchitecture,
                difficulty: .medium,
                hint: "Persistent full-duplex socket."
            ),
            Question(
                text: "In relational database design, why are B-Tree indexes used extensively for column indexing?",
                options: [
                    "B-Trees maintain sorted balance and minimize disk I/O operations for range and point queries",
                    "B-Trees eliminate the need for primary keys",
                    "B-Trees compress audio files",
                    "B-Trees store data only in RAM"
                ],
                correctAnswerIndex: 0,
                explanation: "Self-balancing B-Trees have high fanout, meaning very few disk block reads are needed to traverse millions of rows, excelling at equality (=) and range (<, >, BETWEEN) queries.",
                category: .webArchitecture,
                difficulty: .hard,
                hint: "High fanout balanced tree for disk I/O."
            ),
            Question(
                text: "What is an API Gateway's responsibility in a Microservices architecture?",
                options: [
                    "Acting as a single entry point that routes requests, handles authentication, rate-limiting, SSL termination, and protocol translation",
                    "Running database backups every hour",
                    "Compiling Swift source code",
                    "Hosting DNS servers directly"
                ],
                correctAnswerIndex: 0,
                explanation: "An API Gateway sits in front of backend microservices, handling cross-cutting concerns like auth tokens, rate limits, CORS, monitoring, and routing.",
                category: .webArchitecture,
                difficulty: .easy,
                hint: "Single entry reverse proxy for microservices."
            ),
            Question(
                text: "What is Database Sharding?",
                options: [
                    "Horizontally partitioning database rows across multiple independent database servers based on a shard key",
                    "Creating a read replica in the same rack",
                    "Backing up data to cold tape drives",
                    "Encrypting table passwords"
                ],
                correctAnswerIndex: 0,
                explanation: "Sharding splits massive datasets across multiple independent database instances by hash or range of a shard key to overcome single-node storage and throughput limits.",
                category: .webArchitecture,
                difficulty: .medium,
                hint: "Horizontal data partitioning by key."
            ),
            Question(
                text: "What is the primary advantage of GraphQL over a traditional REST API?",
                options: [
                    "Clients can request precisely the data fields they need in a single round-trip, eliminating over-fetching and under-fetching",
                    "GraphQL does not require network connections",
                    "GraphQL replaces SQL databases",
                    "GraphQL eliminates client-side caching"
                ],
                correctAnswerIndex: 0,
                explanation: "GraphQL allows client queries to specify exact field shapes, avoiding over-fetching extraneous payload data and consolidating multiple REST endpoint calls into one query.",
                category: .webArchitecture,
                difficulty: .medium,
                hint: "Client requests exact fields needed."
            ),
            Question(
                text: "What is an Idempotency Key in payment processing APIs (like Stripe)?",
                options: [
                    "A unique client-generated token that ensures submitting the same request multiple times executes the transaction only once",
                    "The merchant's secret password",
                    "A cryptographic hash of the credit card number",
                    "The server's internal process ID"
                ],
                correctAnswerIndex: 0,
                explanation: "An Idempotency Key prevents accidental double-charging during network timeouts or user retry clicks by recognizing previously processed requests.",
                category: .webArchitecture,
                difficulty: .medium,
                hint: "Prevents duplicate charges on retries."
            ),
            Question(
                text: "In distributed event systems (like Apache Kafka), what is the purpose of a Message Partition?",
                options: [
                    "To allow parallel processing of topic messages across consumer groups while preserving ordering within each partition",
                    "To delete messages after 10 seconds",
                    "To convert JSON to XML",
                    "To block unauthorized consumer IP addresses"
                ],
                correctAnswerIndex: 0,
                explanation: "Partitions allow Kafka topics to scale throughput across multiple consumer instances concurrently, guaranteeing strict ordering within an individual partition.",
                category: .webArchitecture,
                difficulty: .hard,
                hint: "Parallel throughput with ordered partitions."
            ),
            Question(
                text: "What is the difference between Synchronous and Asynchronous microservice communication?",
                options: [
                    "Synchronous (e.g. gRPC/HTTP) blocks the caller waiting for an immediate response, while Asynchronous (e.g. RabbitMQ/Kafka) decouples producer and consumer via message queues",
                    "Synchronous only works in Docker, Asynchronous only in Kubernetes",
                    "Asynchronous communication requires TLS certificates",
                    "Synchronous communication is always faster"
                ],
                correctAnswerIndex: 0,
                explanation: "Synchronous RPC ties caller and receiver lifecycles together. Asynchronous event messaging decouples services, absorbing traffic spikes and handling partial outages gracefully.",
                category: .webArchitecture,
                difficulty: .medium,
                hint: "Immediate blocking request vs decoupled message queue."
            )
        ]
    }
    
    func questions(for category: QuizCategory, count: Int = 5, difficulty: Difficulty? = nil, shuffle: Bool = true) -> [Question] {
        var pool: [Question]
        if category == .quickQuiz {
            pool = allQuestions
        } else {
            pool = allQuestions.filter { $0.category == category }
        }
        
        if let difficulty = difficulty {
            let filtered = pool.filter { $0.difficulty == difficulty }
            if !filtered.isEmpty {
                pool = filtered
            }
        }
        
        if shuffle {
            pool.shuffle()
        }
        
        let targetCount = min(count, pool.count)
        return Array(pool.prefix(targetCount))
    }
    
    var totalQuestionCount: Int {
        allQuestions.count
    }
    
    func count(for category: QuizCategory) -> Int {
        if category == .quickQuiz {
            return allQuestions.count
        }
        return allQuestions.filter { $0.category == category }.count
    }
}
