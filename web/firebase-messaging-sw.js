importScripts(
  'https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js'
);

importScripts(
  'https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js'
);

firebase.initializeApp({
  apiKey: 'AIzaSyCzIDNNRUPXefkYl9nQpZ-yroyEQiHoTKA',
  authDomain: 'mobile-app-2da33.firebaseapp.com',
  projectId: 'mobile-app-2da33',
  storageBucket: 'mobile-app-2da33.firebasestorage.app',
  messagingSenderId: '46233112628',
  appId: '1:46233112628:web:063eab79cfe3c02d44ba61'
});

firebase.messaging().onBackgroundMessage((message) => {
  console.log('FCM background message', message.messageId);
});
