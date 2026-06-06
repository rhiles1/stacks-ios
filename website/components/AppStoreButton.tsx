// Replace href with your App Store URL once the app is live.
const APP_STORE_URL = "#";

export default function AppStoreButton() {
  return (
    <a className="appstore-btn" href={APP_STORE_URL} aria-label="Download on the App Store">
      <svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
        <path d="M16.365 1.43c0 1.14-.42 2.21-1.13 3.02-.78.92-2.06 1.63-3.12 1.55-.13-1.1.42-2.27 1.08-3.01.74-.83 2.05-1.46 3.04-1.5.05.31.05.62.05.94zM20.5 17.1c-.55 1.27-.82 1.84-1.53 2.97-.99 1.57-2.39 3.53-4.12 3.54-1.54.02-1.94-.99-4.03-.98-2.09.01-2.53 1-4.07.98-1.73-.01-3.05-1.78-4.04-3.35C-.02 16.84-.27 12.13 1.43 9.6c1.05-1.57 2.7-2.49 4.26-2.49 1.59 0 2.59 1 3.9 1 1.28 0 2.06-1 3.9-1 1.39 0 2.86.76 3.91 2.06-3.43 1.88-2.87 6.78.1 7.93z" />
      </svg>
      <span>
        <small>Download on the</small>
        <strong>App Store</strong>
      </span>
    </a>
  );
}
