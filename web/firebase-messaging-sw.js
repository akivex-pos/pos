// Import the Firebase scripts
importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js");

// Initialize the Firebase app in the service worker with your project's config
firebase.initializeApp({
    apiKey: "AIzaSyBUdfrkNIo2wOSgxrFyIf0sCUhCskqX72U",
    authDomain: "pos-app-microdato-2026.firebaseapp.com",
    projectId: "pos-app-microdato-2026",
    storageBucket: "pos-app-microdato-2026.firebasestorage.app",
    messagingSenderId: "777041636624",
    appId: "1:777041636624:web:7269ea3f7bd35b24624995",
    measurementId: "G-ZLKK3YBG8G"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
    console.log('[firebase-messaging-sw.js] Received background message ', payload);
    
    const notificationTitle = payload.notification.title;
    const notificationOptions = {
        body: payload.notification.body,
        icon: '/icons/Icon-192.png'
    };

    self.registration.showNotification(notificationTitle, notificationOptions);
});
