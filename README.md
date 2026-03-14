# Pointify - Reward & Gift Management System 🎁

Pointify is a full-stack platform designed to manage user reward points and gift redemptions. It features a modern **Flutter** mobile application for users and administrators, powered by a robust **ASP.NET Core** backend API.

## 🌟 Key Features

### 📱 Frontend (Mobile App)
*   **Intuitive Dashboards**: Real-time view of accumulated points and available rewards.
*   **Advanced Admin Panel**: Complete management interface for users and gifts (Cadeaux).
*   **Premium Design**: Modern Glassmorphism UI with smooth transitions and responsive layouts.
*   **Role-Based Access**: Dedicated views and permissions for Users and Administrators.
*   **API Integration**: Seamless communication with the backend with robust error handling.

### ⚙️ Backend (API)
*   **RESTful Architecture**: Clean and scalable endpoints for all CRUD operations.
*   **SQL Server Integration**: Persistent storage using Entity Framework Core.
*   **Identity Management**: Secure authentication and role assignment logic.
*   **Auto-Documentation**: Configured for testing via **Postman**.

---

## 🛠 Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Mobile** | Flutter, Dart, Google Fonts (Outfit, Inter) |
| **Backend** | ASP.NET Core 8.0, C#, Entity Framework Core |
| **Database** | Microsoft SQL Server |
| **Testing** | Postman, SSMS, Flutter Test |

---

## 🚀 Getting Started

### 1. Backend Setup (.NET)
1.  Navigate to the `yassinfinaleapi` folder.
2.  Open the solution in Visual Studio.
3.  Configure your SQL Server connection string in `appsettings.json`.
4.  Run the following command to initialize the database:
    ```powershell
    dotnet ef database update
    ```
5.  Launch the API (defaults to `http://localhost:5234`).

### 2. Frontend Setup (Flutter)
1.  Navigate to the `final_flutter` folder.
2.  Verify the API address in `lib/models/api.services.dart`:
    *   For Android Emulator: `http://10.0.2.2:5234/api`
    *   For Web/Physical devices: Your local IP address.
3.  Install dependencies and run:
    ```bash
    flutter pub get
    ```
4.  Launch the app:
    ```bash
    flutter run
    ```

---

## 🌐 Networking Configuration
To allow the Android Emulator to communicate with the local API, the server is configured to bind to `0.0.0.0`. 
The app uses the **10.0.2.2** alias to reach the host machine's localhost safely.

---

## 🧪 Testing & QA
*   **API Tests**: All endpoints are validated using **Postman**.
*   **Database**: Managed and verified through **SQL Server Management Studio (SSMS)**.
*   **UI Layout**: Optimized to prevent overflows and ensuring responsiveness across different device sizes.

---

## 📝 License
Created by [Mohamedyassin5](https://github.com/Mohamedyassin5)
