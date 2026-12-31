import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.0/firebase-app.js";
import { getFirestore, collection, addDoc, doc, setDoc, getDoc, getDocs, increment, query, where } from "https://www.gstatic.com/firebasejs/10.12.0/firebase-firestore.js";

const firebaseConfig = {
  apiKey: "AIzaSyDdlYUW5ib0jY8RRPdTiRV5XCOPA2FZoec",
  authDomain: "new-6bf20.firebaseapp.com",
  projectId: "new-6bf20",
  storageBucket: "new-6bf20.firebasestorage.app",
  messagingSenderId: "738670530020",
  appId: "1:738670530020:web:d41b33c0e0ef1a9223cbf1"
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);

window.fbDb2 = db;
window.fbFirestore = { collection, addDoc, doc, setDoc, getDoc, getDocs, increment, query, where };
window.fbSite = 'english';

async function firebasePush(type, data) {
  try {
    if (type === 'logUser') {
      await addDoc(collection(db, "users"), {
        name: data, site: "english", time: new Date().toISOString()
      });
    } else if (type === 'logTest') {
      await addDoc(collection(db, "tests"), {
        ...data, site: "english", time: new Date().toISOString()
      });
    } else if (type === 'logVisit') {
      await addDoc(collection(db, "visits"), {
        ...data, site: "english"
      });
    }
  } catch (e) { console.error("SC_QUEUE_PUSH:", e); }
}

window.SC_QUEUE_PUSH = firebasePush;

if (window.__scQueue && window.__scQueue.length) {
  const q = window.__scQueue.slice();
  window.__scQueue = [];
  q.forEach(([type, data]) => firebasePush(type, data));
}

window.scGetVisitors = async function() {
  try {
    const ref = doc(db, "visits", "english");
    await setDoc(ref, { count: increment(1) }, { merge: true });
    const snap = await getDoc(ref);
    return snap.data().count;
  } catch (e) { console.error("Firebase visitor:", e); return null; }
};

window.scGetUsers = async function() {
  try {
    const snap = await getDocs(collection(db, "users"));
    return snap.docs.map(d => ({ id: d.id, ...d.data() }));
  } catch (e) { console.error("scGetUsers:", e); return []; }
};

window.scGetTests = async function() {
  try {
    const snap = await getDocs(collection(db, "tests"));
    return snap.docs.map(d => ({ id: d.id, ...d.data() }));
  } catch (e) { console.error("scGetTests:", e); return []; }
};
