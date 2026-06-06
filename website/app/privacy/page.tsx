import Link from "next/link";
import type { Metadata } from "next";
import Footer from "@/components/Footer";

export const metadata: Metadata = {
  title: "Privacy Policy — staxxx",
  description: "staxxx collects no personal data.",
};

export default function Privacy() {
  return (
    <>
      <main className="legal">
        <Link href="/" className="back-link">
          ← Back
        </Link>
        <h1 className="display">Privacy Policy</h1>
        <p className="updated">Last updated: June 6, 2026</p>

        <p>
          staxxx (&ldquo;the app&rdquo;) is designed with privacy in mind. This
          policy explains what data the app handles — which is none.
        </p>

        <h2>Data we collect</h2>
        <p>
          <strong>None.</strong> staxxx does not collect, store, or transmit any
          personal data.
        </p>
        <ul>
          <li>The app does not require an account or login.</li>
          <li>
            The app contains no analytics, advertising, tracking, or third-party
            SDKs.
          </li>
          <li>
            Your best score is saved only on your device and never leaves it.
            Deleting the app removes it.
          </li>
        </ul>

        <h2>Data we share</h2>
        <p>
          We do not share any data with anyone, because we do not collect any.
        </p>

        <h2>Children&apos;s privacy</h2>
        <p>
          The app collects no data from anyone, including children under 13.
        </p>

        <h2>Changes to this policy</h2>
        <p>
          If this policy changes, the updated version will be posted on this page
          with a revised date.
        </p>

        <h2>Contact</h2>
        <p>
          Questions? Email{" "}
          <a href="mailto:support@staxxx.app">support@staxxx.app</a>.
        </p>
      </main>
      <Footer />
    </>
  );
}
