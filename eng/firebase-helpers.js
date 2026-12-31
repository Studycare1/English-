import { db } from './firebase.js';
import { collection, addDoc, doc, setDoc, getDoc, increment } from "https://www.gstatic.com/firebasejs/10.12.0/firebase-firestore.js";

window.scSaveUserName = async function(name) {
  try {
    await addDoc(collection(db, "users"), {
      name: name,
      site: "english",
      time: new Date().toISOString()
    });
  } catch (e) { console.error("Firebase user save:", e); }
};

window.scGetVisitors = async function() {
  try {
    const ref = doc(db, "visits", "english");
    await setDoc(ref, { count: increment(1) }, { merge: true });
    const snap = await getDoc(ref);
    return snap.data().count;
  } catch (e) { console.error("Firebase visitor:", e); return null; }
};
