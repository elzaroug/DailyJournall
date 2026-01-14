# AI Integration Log – Daily Journal App 

Course: Mobile Application Development
Semester: Fall 2025
Student Name: ALZAROUQ BEN OMRAN
Date: 2025/12/31

## Project Overview
This project is a Flutter-based Daily Journal application developed as part of the coursework.
The app allows users to view journal entries, add new entries, and interact with a clean UI
supporting light and dark themes.

## AI Usage Summary
AI (ChatGPT) was used as a supportive tool during development to:
- Explain Flutter concepts (StatefulWidget, StatelessWidget, navigation).
- Help structure the project folders (models, screens, widgets, theme).
- Assist in writing clean and readable Dart code.
- Debug common Flutter issues (SnackBar, async context, widget parameters).
- Improve UI consistency and theming.

## Week 1 – AI-Assisted Tasks
- Designed Journal List Screen UI.
- Implemented Add Entry Screen.
- Created reusable widgets (PrimaryButton, AppTextField).
- Added light & dark theme support.
- Implemented SnackBar feedback on save action.
- Handled empty states and demo data.

## Academic Integrity Statement
All code was written, reviewed, and understood by the student.
AI was used only as a learning and assistance tool, not as a replacement
for understanding or independent work.

## Week 2 – AI-Assisted Backend Integration
## Week 3 – AI-Assisted Enhancements
	•	Sample AI Prompts Used
	•	Modifications Made to AI-Generated Code
	•	Challenges & Limitations
	•	Ethical Reflection


⸻

1. AI Tools Used

During the development of this project, the following AI tool was used:
	•	ChatGPT (OpenAI)
Used for:
	•	Code generation and refactoring
	•	Debugging Flutter and Firebase issues
	•	UI/UX improvement suggestions
	•	Firebase integration guidance
	•	Documentation assistance

⸻

2. Areas Where AI Was Used

2.1 UI & Design Assistance

AI was used to:
	•	Suggest improvements for UI layout and spacing
	•	Improve Material Design 3 usage
	•	Enhance login screen design (welcome text, button styles)
	•	Propose reusable widget structures (cards, buttons)

Example Prompt:

“Improve the Flutter login screen UI using Material 3 principles.”

Outcome:
	•	Cleaner layout
	•	Better visual hierarchy
	•	Improved user experience

⸻

2.2 Data Modeling

AI assisted in:
	•	Designing the JournalEntry data model
	•	Adding safe JSON serialization/deserialization
	•	Handling Firestore Timestamp values safely

Example Prompt:

“Create a Dart model class with Firestore support and safe null handling.”

Outcome:
	•	Robust data model
	•	Prevention of runtime crashes caused by null values

⸻

2.3 Firebase Integration

AI was used to:
	•	Guide Firebase Authentication setup (Email/Password)
	•	Design Firestore database structure
	•	Generate Firestore security rules
	•	Debug authentication and permission issues

Example Prompt:

“Explain how to structure Firestore collections for user-based data.”

Outcome:
	•	Firestore structure:  
└── Journals
  └── userUID
      └── entries
          └── entryID

	•	Secure and organized backend

⸻

2.4 CRUD Operations

AI assisted in:
	•	Implementing Create, Read, Update, Delete operations
	•	Using real-time updates via Firestore streams
	•	Error handling for failed network operations

Example Prompt:

“Implement real-time CRUD operations in Flutter using Firestore streams.”

Outcome:
	•	Real-time journal updates
	•	Clean separation between UI and data layer

⸻

2.5 Debugging & Error Resolution

AI was heavily used to:
	•	Diagnose layout errors (e.g. infinite height constraints)
	•	Fix rendering and widget tree issues
	•	Resolve Firestore and FirebaseAuth exceptions

Example Prompt:

“Fix BoxConstraints forces an infinite height error in Flutter.”

Outcome:
	•	Stable UI
	•	Elimination of runtime crashes

⸻

3. Modifications to AI-Generated Code

AI-generated code was not used blindly.
All code was:
	•	Reviewed
	•	Modified
	•	Optimized to match project requirements

Examples of modifications:
	•	Adjusting variable naming
	•	Improving error messages
	•	Enhancing performance and readability
	•	Removing unnecessary logic

⸻

4. Challenges Encountered
	•	Handling Firestore null values in older documents
	•	Flutter layout constraints errors
	•	Firebase authentication edge cases
	•	Managing state during async operations

AI helped identify the root cause of these issues and propose reliable fixes.

⸻

5. Ethical Considerations
	•	AI was used strictly as a development assistant
	•	All architectural decisions and logic understanding were done by the student
	•	No plagiarism: AI output was customized and adapted
	•	Full transparency maintained through this AI Integration Log

⸻

6. Reflection on AI Usage

Using AI significantly:
	•	Improved development speed
	•	Reduced debugging time
	•	Enhanced code quality
	•	Helped understand best practices in Flutter & Firebase

However, critical thinking and manual validation were always required to ensure correctness.

⸻

Conclusion:
AI tools were used responsibly to assist development while maintaining full understanding and ownership of the project.