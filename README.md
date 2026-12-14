# About this repository

This is a copy of a university team project, originally developed by me (Camila Silva), alongside my colleagues Helena Rocha, João Martins and Manuel Sousa, for the **Software Engineering (ESOF)** course at **FEUP**, in the 2025/26 academic year.

**UniVault** is a mobile app where students share study materials and use credits to unlock what others have shared.

How it is built:

- **App:** written in **Dart** with **Flutter**, using **Material Design** (Google's design system). The code has three layers: screens and widgets for the interface, models for the main entities (students, materials, courses, transactions), and a services layer that handles all communication with the backend.
- **Backend:** **Firebase**, with no custom server.
  - **Firebase Authentication** handles registration and login, and only accepts institutional emails (upXXXXXXXXX@up.pt).
  - **Cloud Firestore** stores users, materials, courses and credit transactions.
  - **Firebase Storage** holds the uploaded PDFs and files.
- **Other libraries:** **file_picker** for choosing files to upload, **flutter_pdfview** to read PDFs inside the app, **http** for previews, and **url_launcher** to open files externally.
- **Testing:** **flutter_test**, with unit tests for the models and the credit, filter and validation logic, widget tests for the main screens, and acceptance tests run against a fake version of the app that doesn't need Firebase.
- **Process:** **Scrum** over three sprints, plus an initial sprint where we interviewed students to validate the requirements. We used user stories with acceptance criteria written in **Gherkin**, and tracked the work on a **GitHub Projects** board.

The original development report follows below.

<!-- ## Features to add 

- Server-side credits with Cloud Functions and Firestore security rules, which stops users from cheating credits.
- Ratings and reviews on materials, which students asked for in your interviews.
- Duplicate detection by hashing uploaded files.
- Author stats, such as download counts.
- Dark mode and a Portuguese/English switch.

-->

# UniVault - Development Report

Welcome to the documentation of UniVault - Your study resources, all in one place!

This Software Development Report, tailored for LEIC-ES-2025-26, provides comprehensive details about UniVault, starting from a high-level vision and going into low-level implementation decisions. 

It is organised by the following activities: 

* [Business modeling](#Business-Modelling) 
  * [Product Vision](#Product-Vision)
  * [Features and Assumptions](#Features-and-Assumptions)
* [Requirements](#Requirements)
  * [User stories](#User-stories)
  * [Domain model](#Domain-model)
  * [User interfaces](#User-interfaces)
* [Architecture and Design](#Architecture-And-Design)
  * [Logical architecture](#Logical-Architecture)
  * [Physical architecture](#Physical-Architecture)
  * [Functional prototype](#Functional-Prototype)
* [Project management](#Project-Management)
  * [Sprint 0](#Sprint-0)
  * [Sprint 1](#Sprint-1)
  * [Sprint 2](#Sprint-2)
  * [Sprint 3](#Sprint-3)
  * [Final Release](#Final-Release)

Contributions are expected to be made exclusively by the initial team, but we may open them to the community, after the course, in all areas and topics: requirements, technologies, development, experimentation, testing, etc.

Please contact us!

Thank you!

* Camila Silva - up202109812@fe.up.pt
* Helena Rocha - up202407255@up.pt
* João Martins - up202404550@up.pt
* Manuel Sousa - up202407257@up.pt

---
## Business Modelling

Business modeling in software development involves defining the product's vision, understanding market needs, aligning features with user expectations, and setting the groundwork for strategic planning and execution.

### Product Vision

UniVault aims to become the central hub for sharing and accessing high-quality study resources within the FEUP community, enabling students to collaboratively improve academic success through a credit-based knowledge exchange system.

Our objective is to ensure that every student has easy access to study content that resonates with their own study methods and style in order to prevent them from feeling lost. To achieve this, we devised UniVault, a centralized platform that allows students to share and access study materials efficiently.

### Features and Assumptions

 - Upload Materials - users can upload study materials (PDFs, summaries, notes) to share with others.
 - Delete Materials - users can remove their own uploaded materials.
 - Earn Credits - users can earn credits by uploading study materials.
 - Spend Credits - users can spend their credits to access materials shared by other users.
 - Filters - users can filter materials by course and degree.
 - Search Bar - users can search directly for materials or users.

## Requirements

### User Stories
<!-- 
In this section you should describe all kinds of requirements for your module: functional and non-functional requirements.

For LEIC-ES-2025-26, the requirements will be gathered and documented as user stories. 

Please add in this section a concise summary of all the user stories (not each user story!).

**User stories as GitHub Project Items**
The user stories themselves should be created and described as items in your GitHub Project with the label "user story". 

A user story is a description of a desired functionality told from the perspective of the user or customer. A starting template for the description of a user story is *As a < user role >, I want < goal > so that < reason >.*

Name the item with either the full user story or a shorter name (recommended). In the “comments” field, add relevant notes, mockup images, and acceptance test scenarios, linking to the acceptance tests when available, and finally estimate value and effort.

**INVEST in good user stories**. 
You may add more details after, but the shorter and complete, the better. In order to decide if the user story is good, please follow the [INVEST guidelines](https://xp123.com/articles/invest-in-good-stories-and-smart-tasks/).

**User interface mockups**.
After the user story text, you should add a draft of the corresponding user interfaces, a simple mockup or draft, if applicable.

**Acceptance tests**.
For each user story you should write also the acceptance tests (textually in [Gherkin](https://cucumber.io/docs/gherkin/reference/)), i.e., a description of scenarios (situations) that will help to confirm that the system satisfies the requirements addressed by the user story.


**Value and effort**.
At the end, it is good to add a rough indication of the value of the user story to the customers (e.g. [MoSCoW](https://en.wikipedia.org/wiki/MoSCoW_method) method) and the team should add an estimation of the effort to implement it using points in a kind-of-a Fibonnacci scale (1,2,3,5,8,13,20,40, no idea).

-->

**- Acceptance Tests**

Acceptance tests are defined for each user story using the Gherkin syntax (Given–When–Then). They describe the expected behavior of the system from the user's perspective and ensure that each requirement is properly implemented and validated.

### Domain model

The UniVault domain model represents a platform where students can share and access study materials using a credit-based system.

Students can publish and purchase materials. Each student has personal information and a credit balance that is updated through transactions. 
Transactions represent the exchange of credits, either when a student spends credits to unlcock materials or earns them by having other users unlocking their published content.

Materials are uploaded by students and are associated with courses. Courses are linked to degrees and help organize materials by academic context.

![DomainModel](images/domain_uml.png)

## Architecture and Design
<!--
The architecture of a software system encompasses the set of key decisions about its organization. 

A well written architecture document is brief and reduces the amount of time it takes new programmers to a project to understand the code to feel able to make modifications and enhancements.

To document the architecture requires describing the decomposition of the system in their parts (high-level components) and the key behaviors and collaborations between them. 

In this section you should start by briefly describing the components of the project and their interrelations. You should describe how you solved typical problems you may have encountered, pointing to well-known architectural and design patterns, if applicable.
-->


### Logical architecture

The UniVault application follows a layered architecture composed of three main components and external services.

The UI layer is responsible for rendering the application and handling user interactions, such as searching, uploading, and accessing materials. It communicates with the Business Logic layer, which processes core functionalities including authentication, credit management, material access, and filtering. 

The Data Access component, part of the app, manages communication with external services. External services handle authentication and data storage, ensuring secure login and persistence of user information, materials, and transactions.

![LogicalView](images/logical_architecture.png)


### Physical architecture

The UniVault system follows a client-server architecture supported by Firebase cloud services.

Users interact with the application through the UniVault app developed in Flutter, running on their device and using local storage when needed. 

The app communicates with Firebase services, in which Firebase Authentication manages user login and security, while Firestore Database stores application data such as users, materials, and transactions. Firebase Storage is used to store uploaded study materials like PDFs and documents.

![PhysicalArchitecture](images/physical_architecture.png)


### Functional prototype
<!--
To help on validating all the architectural, design and technological decisions made, we usually implement a functional prototype, a thin vertical slice of the system integrating as much technologies as we can.

In this subsection please describe which feature, or part of it, you have implemented, and how, together with a snapshot of the user interface, if applicable.

At this phase, instead of a complete user story, you can simply implement a small part of a feature that demonstrates thay you can use the technology, for example, show a screen with the app credits (name and authors).
-->

## Project management
<!--
Software project management is the art and science of planning and leading software projects, in which they are planned, implemented, monitored and controlled.

In the context of ESOF, we recommend each team to adopt a set of project management practices and tools capable of registering tasks, assigning tasks to team members, adding estimations to tasks, monitor tasks progress, and therefore being able to track their projects.

Common practices of managing agile software development with Scrum are: backlog management, release management, estimation, Sprint planning, Sprint development, acceptance tests, and Sprint retrospectives.

You can find below information and references related with the project management: 

* Backlog management: Product backlog and Sprint backlog in a [Github Projects board](https://github.com/orgs/FEUP-LEIC-ES-2023-24/projects/64);
* Release management: [v0](#), v1, v2, v3, ...;
* Sprint planning and retrospectives: 
  * plans: screenshots of Github Projects board at begin and end of each Sprint;
  * retrospectives: meeting notes in a document in the repository, addressing the following questions:
    * Did well: things we did well and should continue;
    * Do differently: things we should do differently and how;
    * Puzzles: things we don’t know yet if they are right or wrong;
    * list of a few improvements to implement next Sprint;

-->

### Sprint 0

#### Validate Requirements 

**Target User Feedback**
In order to validate the proposed application and better understand user needs, we conducted interviews with potential target users from FEUP. By speaking with these users, we collected qualitative feedback regarding their study habits and expectations for a platform focused on sharing and accessing study materials.
The goal was to identify common problems when searching for study resources and to understand which features users consider essential.

**Interview 1 — LEIC Student (2nd Year)**
The first interview was conducted with a second-year LEIC student who frequently relies on past exams and shared summaries to prepare for evaluations.
The student reported that study materials are currently spread across multiple platforms such as WhatsApp groups and shared drives, making them difficult to organize and verify. A major concern mentioned was the lack of reliability and quality control of available materials.
The following features were identified as essential:
-	Ability to search materials by course unit 
-	Filtering by academic year 
-	Rating system to evaluate material quality 
-	Removal or prevention of duplicate files 
The participant emphasized that saving time when searching for reliable resources would be the main benefit of such an application.

**Interview 2 — L.EGI Student (3rd Year)**
The second interview involved a third-year L.EGI student who regularly creates personal summaries and study notes.
This student expressed interest in contributing materials but highlighted the lack of motivation in existing sharing systems, mainly because authorship is not recognized. The participant stated that contributors should receive visible credit for their work.
The following features were considered important:
-	Visibility of downloads or usage statistics 
-	Simple and fast upload process 
-	Organized repository structured according to FEUP courses 
The interview also revealed that recognition and ease of contribution are key factors encouraging students to share materials.

**From the interviews, some insights were identified:**
-	Students require a centralized and organized repository of study materials. 
-	Trust and quality validation mechanisms are essential. 
- Contributors are more willing to share content when recognition is provided. 



## Sprint 1

### Scrumboard
### Start
<img width="1487" height="760" alt="Start1" src="https://github.com/user-attachments/assets/b00d1702-73b6-419e-862b-99dce8590b02" />

### End
<img width="1484" height="761" alt="End1" src="https://github.com/user-attachments/assets/959ae6c6-dd17-4958-b464-573fbf4b07fa" />

### Review: end of sprint 1
In this sprint 1, we were able to implement some features which we consider fundamental for our app. The features were:
- Filter
- Search
- Log in
- Share content
- Unlock content

However, some of these features we didn't accomplish our final objective so they still need some adjustments. For example, we created a Firebase Firestore in order to keep the content shared in our own database. Although, we still need to make sure that the content the user unlocks stays unlocked and somehow stored and the log in has some type of autentication. 

## Sprint 2

### Scrumboard
### Start
<img width="1497" height="853" alt="Captura de ecrã 2026-05-07 182216" src="https://github.com/user-attachments/assets/da545095-f605-4a49-80cc-7b9ad6c9f6d6" />

### End
<img width="1122" height="861" alt="Captura de ecrã 2026-05-07 182246" src="https://github.com/user-attachments/assets/975e8666-71c9-4c53-8bbc-1b5ae9ccb85c" />

### Review: end of sprint 2
In this sprint 2, we were able to implement some features which we consider fundamental for our app. The features were:
- Profile : Personal section where the user can view both the content they have shared and the content they have purchased.
- Like content : Allows users to mark content they are interested in.
- Delete content : Implemented in the user profile that allows users to remove content they no longer wish to share.
- Register : Allows new users to create an account in the application.
- Log Out : Allows users to end their session in the application.
  
We also upgraded some unfinished features:
- Unlock content : Allows users to unlock and access restricted materials using credits.
- Log In : Allows registered users to access their account in the application.
- Fiter : Allows users to filter and search content according to specific criteria.

To conclude, in this sprint we managed to implement the features that were previously planned and also implement some new ones. This release version is not at 100%, but the app already runs as the final one, with some details to improve in the future (as the final authentication and the earning system after selling). 

We may also add new user stories of some features that we want to implement but we did not realised in the past.

## Sprint 3

### Scrumboard
### Start
<img width="1479" height="748" alt="Captura de ecrã 2026-05-22 144316" src="https://github.com/user-attachments/assets/21fa3129-1aa6-4753-b3c9-a49884bbf8be" />

### End 
<img width="1118" height="869" alt="Captura de ecrã 2026-05-28 161642" src="https://github.com/user-attachments/assets/fe772282-afd5-4d1f-bb3d-c4d14c19b0c1" />

### Review: End of Sprint 3

During Sprint 3, we implemented several new features and improvements that made the application more complete and closer to the final product.

#### New Features
- Opening study materials – Initial implementation of the functionality to open uploaded summaries/files.
- Preview of study materials – Users can now preview summaries before unlocking them.
- Register screen – Creation of the registration page with email, name, password, and password confirmation fields.
- Credit reward system – Users can now earn credits after every 5 purchases of their content made in the app.

#### Corrections and Improvements
- Filter improvements – Added and completed more subjects and courses in the filtering system.
- Register/Login validation – Authentication was improved so that only institutional emails in the format up123456@up.pt are accepted.
- Profile updates – Updated the profile section to correctly display the new user name field.
- Author correction – Study materials now correctly display the author’s name instead of incorrect or placeholder information. 

### Retrospective of Sprint 3

Sprint 3 represented the final stage of development of the project. During this sprint, we successfully implemented all the features planned for the final release and improved several existing functionalities to provide a more complete and stable user experience.

The team implemented important functionalities such as opening study materials, previewing summaries before unlocking them, a complete register system, and a credit reward mechanism that grants users credits after every 5 purchases. In addition, several corrections were made to the filtering system, authentication validation, profile information, and author identification in uploaded materials.

At the end of this sprint, the application achieved the objectives initially defined for the project. The platform is now fully functional and behaves according to the expected final version of UniVault.

The work throughout the sprint was well distributed among team members, allowing the project to progress consistently and efficiently. Overall, Sprint 3 concluded the development process successfully, resulting in a stable final product ready for delivery.

### Use of Artificial Intelligence

During the development of this project, Artificial Intelligence tools were used as complementary support to the team’s work. AI tools (mainly ChatGPT and Claude) were used as development support tools for debugging, project organization, without replacing the analysis, implementation, and validation carried out by the team members.

AI tools were used to support several aspects of the development process, including:

- assistance in the initial project structure and component organization;
- suggestions and improvements for existing base tests;
- support in the implementation and refinement of certain features;
- identification and correction of small bugs, compilation errors, and merge conflicts;
- clarification of questions related to Flutter, Firebase, Git, and branch management;
- improvements in code readability, consistency, and maintainability.

### Setup
 
### Requirements
 
| Tool | Version |
|---|---|
| Flutter SDK | ≥ 3.38.0 |
| Dart SDK | ≥ 3.11.0 | bundled with Flutter |
| Android Studio | any recent |
| Git | any recent |
 
Android Studio is needed for the Android SDK and to run an emulator. During installation, make sure **Android SDK**, **Android SDK Command-line Tools**, and **Android Virtual Device** are checked.
 
### Run locally
 
```bash
flutter pub get
flutter run
```
 
Before running, start an Android emulator from Android Studio (AVD Manager) or connect a physical device with USB debugging enabled. If `flutter doctor` reports missing Android licences, run `flutter doctor --android-licenses` first.

### Pitch

O UniVault é uma plataforma criada para ajudar estudantes a encontrar e partilhar materiais de estudo de forma simples e organizada. Em vez de procurar apontamentos, resumos ou exames em grupos de WhatsApp, drives ou outras plataformas dispersas, os utilizadores encontram tudo num único local.

Ao criar uma conta, cada estudante pode explorar materiais filtrando por curso ou unidade curricular, pesquisar conteúdos específicos e visualizar uma prévia antes de os desbloquear. O acesso aos materiais funciona através de um sistema de créditos: os utilizadores ganham créditos ao partilhar os seus próprios recursos e utilizam esses créditos para desbloquear conteúdos disponibilizados por outros estudantes. Além disso, cada utilizador possui um perfil onde pode gerir os materiais que partilhou, acompanhar os conteúdos que adquiriu e contribuir para o crescimento da comunidade académica.

Em resumo, o UniVault transforma a partilha de conhecimento num processo mais organizado, acessível e colaborativo, ajudando os estudantes a estudar de forma mais eficiente.
