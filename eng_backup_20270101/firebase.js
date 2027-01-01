import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.0/firebase-app.js";
import { getFirestore } from "https://www.gstatic.com/firebasejs/10.12.0/firebase-firestore.js";

const firebaseConfig = {
  apiKey: "AIzaSyDdlYUW5ib0jY8RRPdTiRV5XCOPA2FZoec",
  authDomain: "new-6bf20.firebaseapp.com",
  projectId: "new-6bf20",
  storageBucket: "new-6bf20.firebasestorage.app",
  messagingSenderId: "738670530020",
  appId: "1:738670530020:web:d41b33c0e0ef1a9223cbf1"
};

const app = initializeApp(firebaseConfig);
export const db = getFirestore(app);
