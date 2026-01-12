// === CONFIGURATION FIREBASE ===
const firebaseConfig = {
  apiKey: "AIzaSyAq1xUlhcL-dzCb_7NpsD2USjZkJuekd8g",
  authDomain: "fasotech-fd7a7.firebaseapp.com",
  databaseURL: "https://fasotech-fd7a7-default-rtdb.europe-west1.firebasedatabase.app",
  projectId: "fasotech-fd7a7",
  storageBucket: "fasotech-fd7a7.firebasestorage.app",
  messagingSenderId: "658692725308",
  appId: "1:658692725308:web:9e81ed600358c2af010139"
};

// Initialiser Firebase
const app = firebase.initializeApp(firebaseConfig);
const auth = firebase.auth();
const database = firebase.database();

// ==== FONCTIONS AUTHENTIFICATION ====

// Inscription
function signUp(email, password, role){
  auth.createUserWithEmailAndPassword(email, password)
    .then((userCredential) => {
      const user = userCredential.user;
      // Stocker l’utilisateur dans Realtime Database
      database.ref('users/' + user.uid).set({
        email: email,
        role: role
      });
      alert('Inscription réussie !');
    })
    .catch((error) => alert(error.message));
}

// Connexion
function login(email, password){
  auth.signInWithEmailAndPassword(email, password)
    .then((userCredential) => {
      const user = userCredential.user;
      alert('Connexion réussie !');
      // Rediriger vers la page principale
      window.location.href = "index.html";
    })
    .catch((error) => alert(error.message));
}
