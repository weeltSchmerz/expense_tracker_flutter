# Expense Tracker App

A Flutter application for tracking daily expenses using local device storage with the `shared_preferences` package.


## Features

- Add daily expenses
- View all saved expense records in a `ListView`
- Edit existing expenses
- Delete expense records
- Store data locally using `SharedPreferencesAsync` from the `shared_preferences` package
- Data remains available after closing and restarting the app
- Form validation for required fields and valid amount input
- Expense fields:
  - Expense Title
  - Amount
  - Category
  - Date
  - Note / Description

## Screenshots
![Home](Screenshot_1780368481.png)
![Add Expense](Screenshot_1780368490.png)
![edit expense](Screenshot_1780368626.png)

## Packages Used

```yaml
shared_preferences: ^2.5.5
intl: ^0.20.2
```

## How to Run the Project

1. Clone the repository:

```bash
git clone https://github.com/your-username/expense_tracker_flutter.git
```

2. Go to the project folder:

```bash
cd expense_tracker_flutter
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the app:

```bash
flutter run
```
