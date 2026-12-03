import { initializeApp } from "https://www.gstatic.com/firebasejs/13.4.0/firebase-app.js";

import {
    getAuth,
    GithubAuthProvider,
    signInWithPopup,
    signOut,
    onAuthStateChanged
} from "https://www.gstatic.com/firebasejs/13.4.0/firebase-auth.js";

import {
    getFirestore,
    collection,
    addDoc,
    getDocs
} from "https://www.gstatic.com/firebasejs/13.4.0/firebase-firestore.js";

const firebaseConfig = {
    apiKey: "AIzaSyCzIDNNRUPXefkYl9nQpZ-yroyEQiHoTKA",
    authDomain: "mobile-app-2da33.firebaseapp.com",
    projectId: "mobile-app-2da33",
    storageBucket: "mobile-app-2da33.firebasestorage.app",
    messagingSenderId: "46233112628",
    appId: "1:46233112628:web:063eab79cfe3c02d44ba61"
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);
const auth = getAuth(app);
const provider = new GithubAuthProvider();

const message = document.getElementById("message");
const authStatus = document.getElementById("authStatus");

// Вход через GitHub
document.getElementById("githubLogin").onclick = async () => {
    try {
        await signInWithPopup(auth, provider);
    } catch (error) {
        authStatus.textContent = error.message;
    }
};

// Выход из аккаунта
document.getElementById("logout").onclick = async () => {
    await signOut(auth);
};

// Проверка авторизации
onAuthStateChanged(auth, (user) => {
    document.getElementById("githubLogin").hidden = !!user;
    document.getElementById("logout").hidden = !user;
    document.getElementById("registerButton").disabled = !user;
    document.getElementById("loadUsers").disabled = !user;

    if (user) {
        authStatus.textContent = "Вы вошли как: " +
            (user.displayName || user.email || user.uid);
        loadUsers();
    } else {
        authStatus.textContent = "Вы не авторизованы";
        document.getElementById("users").innerHTML = "";
    }
});

// Добавление пользователя
document.getElementById("registerForm").onsubmit = async (event) => {
    event.preventDefault();

    const name = document.getElementById("name").value;
    const email = document.getElementById("email").value;

    try {
        await addDoc(collection(db, "users"), {
            name: name,
            email: email
        });

        message.textContent = "Пользователь добавлен!";
        event.target.reset();
        loadUsers();

    } catch (error) {
        message.textContent = error.message;
    }
};

// Получение списка пользователей
async function loadUsers() {
    try {
        const snapshot = await getDocs(collection(db, "users"));
        const list = document.getElementById("users");

        list.innerHTML = "";

        snapshot.forEach((doc) => {
            const user = doc.data();
            const li = document.createElement("li");

            li.textContent = user.name + " — " + user.email;
            list.appendChild(li);
        });

    } catch (error) {
        message.textContent = error.message;
    }
}

document.getElementById("loadUsers").onclick = loadUsers;
