# Module 04: Diary App

A diary app made with **Flutter** and **Firebase**. I log in, then I can
create, read and delete my diary entries.

```bash
flutter pub get
flutter run -d chrome --web-port=5050
```

## What I did

1. **Connected Firebase**, because it gives me the login and the database.
   It starts in `main.dart`, before the app is shown.
2. **Made the login (ex00)** with Google and GitHub in `auth_page.dart`.
   Google or GitHub checks the password, so my app never sees it.
3. **Protected the diary page.** `authStateChanges()` tells the app if a user
   is logged in: if yes, it shows the diary. If no, it shows the login page.
4. **Made the database (ex01)** in Firestore. Each entry in `notes` has:
   `usermail`, `date`, `title`, `icon` (the feeling) and `text`.
5. **Made the diary page:**
   - Create: `add()` in `new_entry_page.dart`
   - List: `snapshots()` in `entry_list.dart`. It listens to the database, so
     the list updates by itself.
   - Read and delete: `entry_page.dart`, with `delete()`
6. **Wrote security rules** in Firebase, so each user can read, create and
   delete only their own entries.

## Questions they may ask

- **Is the `apiKey` a secret?** No, it only says which project it is. The
  security rules protect the data.
- **Same email on Google and GitHub?** Firebase allows one account per email,
  so `linkWithCredential` joins them.
- **What if something fails?** `try/catch` shows a message, and the app does
  not crash.
