import { db } from './firebase.js';
import { collection, addDoc, doc, setDoc, getDoc, increment } from "https://www.gstatic.com/firebasejs/10.12.0/firebase-firestore.js";

async function firebasePush(type, data) {
  try {
    if (type === 'logUser') {
      await addDoc(collection(db, "users"), {
        name: data,
        site: "english",
        time: new Date().toISOString()
      });
    } else if (type === 'logTest') {
      await addDoc(collection(db, "tests"), {
        ...data,
        site: "english",
        time: new Date().toISOString()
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
