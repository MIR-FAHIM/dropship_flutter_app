# Release guide

The code is ready. These steps need the owner: a key, passwords, the Play
account or a real phone.

## 1. Make the release key (once)

Run in PowerShell. It asks for a password; choose a strong one.

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -keystore "$HOME\resellerbrain-release.jks" -alias resellerbrain -keyalg RSA -keysize 2048 -validity 10000
```

Keep a copy of the file and the password in two safe places. Never put them in
git or in a chat.

Then make `android/key.properties` (git ignores it):

```
storeFile=C:/Users/YOUR-NAME/resellerbrain-release.jks
storePassword=...
keyAlias=resellerbrain
keyPassword=...
```

## 2. Build for the Play Store

Raise `version:` in `pubspec.yaml` first; the number after `+` must be higher
than in every earlier upload.

```powershell
flutter build appbundle --release
```

File: `build/app/outputs/bundle/release/app-release.aab`. Without
`key.properties` this command stops with a message, because Google refuses the
debug key. A release APK still builds without it, for testing.

People who have an older APK that was signed with the debug key must uninstall
it before they can install the new one. They then log in again.

## 3. Play Console

- Turn on Play App Signing (the default) and upload the `.aab` to Internal
  testing first.
- Privacy policy: https://resellerbrain.com/privacy-policy
- App access: Google needs a test login, or it refuses the app. Use an account
  made only for this.
- Data safety: the app sends name, phone, email, address, orders, payment
  account numbers, photos that people upload, activity in the app, and the push
  address of the phone. The app contains Google Analytics and the Facebook SDK,
  so say Yes to the advertising ID.
- Listing: icon 512 x 512, feature picture 1024 x 500, at least 2 screenshots.

## 4. Facebook login comes back into the app

1. Play Console, App integrity, App signing: copy the SHA-256 of the app signing
   key and of the upload key.
2. Put both in `docs/assetlinks.json` and save it in the website project as
   `public/.well-known/assetlinks.json`, then deploy the website.
3. https://resellerbrain.com/.well-known/assetlinks.json must show this text.
   Today it shows the website's home page, because the file is not there.
4. Install the app again; Android checks the file at install.

Until then the login ends on the website and the app loads the pages again when
it opens, as before.

## 5. Push messages

The app has its side. On the server, `FIREBASE_PROJECT_ID` and
`FIREBASE_CREDENTIALS` must be of the same Firebase project as
`android/app/google-services.json`. Test with your own account only: log in on
the phone, then send `POST /notifications/test-push` as an admin.

## 6. First release in App Updates

Admin panel, App Updates: add the version from step 2 with the Play Store
address, after the app is public there. Before that nobody gets an update
message.

## 7. Check on real phones, with a test account

- [ ] A small phone and a large one, Android 8 or older and Android 14 or newer
- [ ] Login, wrong password, logout, login with another account
- [ ] Slow internet, no internet, internet that comes back
- [ ] Large text in the phone settings
- [ ] Order from a product and from the cart, with and without advance payment
- [ ] Save photos to the gallery, share, upload a photo
- [ ] Push: app open, in the background, closed; a tap opens the right page
- [ ] After logout no push of that account comes
- [ ] Facebook: connect, choose a page in the app, post a product
- [ ] Withdraw request, support ticket with a photo, invoice PDF
