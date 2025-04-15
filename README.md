# MarkPro+ | Student Marks Management System

![MarkPro+ Logo](assets/logo.png)

MarkPro+ is an innovative student marks management system designed for educational institutions. Built with Flutter and Firebase, it offers a modern, responsive, and intuitive interface for managing student assessments across different types of evaluations.

## 🌟 Innovative Features

### 1. Smart Analytics & Performance Tracking
- **Real-time Performance Analytics**: Dynamic visualization of student performance across labs, mids, and assignments
- **Intelligent Performance Levels**: Automatic categorization of performance (Excellent, Very Good, Good, Average, Needs Improvement)
- **Color-coded Performance Indicators**: Visual representation of performance levels for quick assessment

### 2. Flexible Assessment Management
- **Multi-type Assessment Support**: 
  - Laboratory Experiments with experiment-wise marks
  - Mid-term Examinations with internal assessment tracking
  - Assignments with detailed marking system
- **Batch Processing**: Efficiently manage entire classes with branch, year, and section filtering

### 3. Advanced Data Organization
- **Hierarchical Structure**: Organized by Branch → Year → Section → Student
- **Smart Data Retrieval**: Efficient data fetching with Firebase Firestore
- **Real-time Updates**: Instant reflection of marks and assessment changes

### 4. User Experience Innovations
- **Responsive Design**: Works seamlessly across desktop and mobile devices
- **Intuitive Navigation**: Clean and modern UI with GetX state management
- **Progressive Web App**: Install and use like a native app

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest version)
- Firebase account and project setup
- Git for version control

### Installation

1. Clone the repository:
```bash
git clone https://github.com/kinghoys/MarkPro-Plus.git
```

2. Install dependencies:
```bash
cd MarkPro-Plus
flutter pub get
```

3. Configure Firebase:
   - Add your Firebase configuration to `lib/firebase_options.dart`
   - Enable Authentication and Firestore in Firebase Console

4. Run the app:
```bash
flutter run -d chrome
```

## 🏗️ Architecture

MarkPro+ follows a clean architecture pattern with feature-first organization:

```
lib/
  ├── src/
  │   ├── features/
  │   │   ├── analytics/
  │   │   ├── assignments/
  │   │   ├── auth/
  │   │   ├── labs/
  │   │   ├── mids/
  │   │   └── students/
  │   └── shared/
  └── main.dart
```

## 🔒 Security

- **Firebase Authentication**: Secure user authentication system
- **Firestore Rules**: Granular access control for data security
- **Role-based Access**: Different permissions for different user roles

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for the robust backend services
- All contributors who help improve MarkPro+

---

Developed with ❤️ for educational institutions
