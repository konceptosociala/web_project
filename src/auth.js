const firebaseConfig = {
  apiKey: import.meta.env.VITE_FIREBASE_API_KEY,
  authDomain: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN,
  projectId: import.meta.env.VITE_FIREBASE_PROJECT_ID,
  appId: import.meta.env.VITE_FIREBASE_APP_ID,
};

const isConfigured = Object.values(firebaseConfig).every(Boolean);

const NOT_CONFIGURED =
  "Вхід не налаштовано: додайте ключі Firebase у файл .env (див. README).";

const ERROR_MESSAGES = {
  "auth/popup-blocked": "Браузер заблокував вікно входу. Дозвольте спливаючі вікна для цього сайту.",
  "auth/network-request-failed": "Немає з'єднання з мережею. Спробуйте ще раз.",
  "auth/unauthorized-domain": "Цей домен не додано до дозволених у налаштуваннях Firebase.",
  "auth/operation-not-allowed": "Цей спосіб входу вимкнено в налаштуваннях Firebase.",
  "auth/account-exists-with-different-credential":
    "Акаунт з цією поштою вже існує з іншим способом входу.",
};

const SILENT_ERRORS = new Set(["auth/popup-closed-by-user", "auth/cancelled-popup-request"]);

function toElmUser(user) {
  if (!user) return null;
  return {
    uid: user.uid,
    name: user.displayName || user.email || "Користувач",
    email: user.email,
    photo: user.photoURL,
  };
}

function describeError(error) {
  if (SILENT_ERRORS.has(error?.code)) return "";
  return ERROR_MESSAGES[error?.code] || "Не вдалося увійти. Спробуйте пізніше.";
}

export function connectAuth(ports) {
  if (!isConfigured) {
    ports.authChanged.send(null);
    ports.signIn.subscribe(() => ports.authFailed.send(NOT_CONFIGURED));
    ports.signOut.subscribe(() => ports.authChanged.send(null));
    return;
  }

  const ready = Promise.all([import("firebase/app"), import("firebase/auth")]).then(
    ([{ initializeApp }, authSdk]) => {
      const auth = authSdk.getAuth(initializeApp(firebaseConfig));
      authSdk.onAuthStateChanged(auth, (user) => ports.authChanged.send(toElmUser(user)));
      return { auth, authSdk };
    },
  );

  ready.catch((error) => {
    console.error("Не вдалося завантажити Firebase", error);
    ports.authChanged.send(null);
  });

  ports.signIn.subscribe(async (provider) => {
    try {
      const { auth, authSdk } = await ready;
      if (provider !== "google") throw new Error(`Невідомий провайдер: ${provider}`);
      await authSdk.signInWithPopup(auth, new authSdk.GoogleAuthProvider());
    } catch (error) {
      console.error(error);
      ports.authFailed.send(describeError(error));
    }
  });

  ports.signOut.subscribe(async () => {
    try {
      const { auth, authSdk } = await ready;
      await authSdk.signOut(auth);
    } catch (error) {
      console.error(error);
      ports.authFailed.send("Не вдалося вийти. Спробуйте ще раз.");
    }
  });
}
