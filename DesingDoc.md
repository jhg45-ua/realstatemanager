# Application Development Plan with Flutter and Appwrite

## 1. General Project Idea

The application will allow apartment owners (both regular and tourist rentals) to communicate with maintenance companies to manage incidents. Owners will be able to report problems (such as broken blinds or non-working showers), and companies, through their operators, will be able to respond and update the status of these incidents by assigning specific tasks to each operator.

---

## 2. Planning

### Functional Requirements

#### Owners:
- Registration and login.
- Register incidents with description, photos, and priority level.
- View responses and the status of their incidents.

#### Maintenance Companies:
- Registration and login.
- View incidents from their clients.
- Assign incidents to operators within the company.
- Respond to and update the status of incidents.

#### Operators:
- Registration or internal assignment (according to the flow defined by the company).
- View assigned tasks (incidents).
- Update the status of the task and add comments or evidence (photos, notes).

#### Both:
- Real-time notifications for status changes or new incidents.

### Non-Functional Requirements

- **Cross-Platform**: Works on Android, iOS, and Web.
- **Scalable**: Capable of handling multiple companies, owners, and operators.
- **Security**: Well-defined roles and protected data.

---

## 3. Technology Stack

### Frontend (Mobile Application)

- **Flutter**: Efficient cross-platform development with a native interface.
- **Dart**: Programming language optimized for mobile applications.

### Backend (With Appwrite)

- **Appwrite**: Provides authentication, database, file storage, and integrated real-time notifications.
  - **Authentication**: Registration and login with roles (owners, companies, and operators).
  - **Database**: Document-based, ideal for managing incidents, users, companies, and operators.
  - **Realtime**: Real-time notifications for updates on incidents.
  - **Storage**: For incident images (e.g., photos of the problem).

---

## 4. App Architecture

### Users and Roles

- **Owners**:
  - Can report incidents, view their status, and receive notifications.
- **Companies**:
  - Can view their clients' incidents, assign them to operators, update them, and communicate with them.
- **Operators**:
  - Integrated within the maintenance company structure.
  - Receive assigned tasks and update the status of incidents as they progress with repairs.
- **Roles and Permissions**:
  - Uses Appwrite's permission system to differentiate access and actions between owners, companies, and operators.

### Incident Management

- **Incidents** have the following fields:
  - Description.
  - Optional photo.
  - Status (new, in progress, resolved).
  - Creation and last update date.
  - **Assigned operator**: Identifier of the operator who will handle the task.
- **Relationships**:
  - Owners → Companies → Operators → Incidents.

### Notification Flow

- When an owner creates an incident, the assigned company receives a notification.
- The company assigns the incident to an operator, who also receives a notification.
- When the operator responds or updates the status, both the company and the owner receive a notification.

