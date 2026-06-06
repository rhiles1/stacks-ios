import Link from "next/link";
import type { Metadata } from "next";
import Footer from "@/components/Footer";

export const metadata: Metadata = {
  title: "Terms of Service — staxxx",
  description: "Terms of Service for the staxxx game.",
};

export default function Terms() {
  return (
    <>
      <main className="legal">
        <Link href="/" className="back-link">
          ← Back
        </Link>
        <h1 className="display">Terms of Service</h1>
        <p className="updated">Last updated: June 6, 2026</p>

        <p>
          These Terms of Service (&ldquo;Terms&rdquo;) govern your use of the
          staxxx mobile application (&ldquo;the app&rdquo;). By downloading or
          using the app, you agree to these Terms. If you do not agree, please do
          not use the app.
        </p>

        <h2>1. License</h2>
        <p>
          We grant you a personal, non-exclusive, non-transferable, revocable
          license to download and use the app for your own personal,
          non-commercial entertainment on devices you own or control, in
          accordance with the Apple App Store Terms of Service.
        </p>

        <h2>2. Acceptable use</h2>
        <p>You agree not to:</p>
        <ul>
          <li>
            copy, modify, reverse-engineer, decompile, or create derivative works
            of the app, except where permitted by law;
          </li>
          <li>distribute, sell, rent, or sublicense the app; or</li>
          <li>use the app for any unlawful purpose.</li>
        </ul>

        <h2>3. Intellectual property</h2>
        <p>
          The app, including its design, code, graphics, and audio, is owned by
          the developer and protected by applicable intellectual property laws.
          These Terms do not transfer any ownership to you.
        </p>

        <h2>4. Privacy</h2>
        <p>
          The app does not collect personal data. See our{" "}
          <Link href="/privacy">Privacy Policy</Link> for details.
        </p>

        <h2>5. No warranty</h2>
        <p>
          The app is provided &ldquo;as is&rdquo; and &ldquo;as available&rdquo;
          without warranties of any kind, whether express or implied, including
          but not limited to merchantability, fitness for a particular purpose,
          and non-infringement. We do not warrant that the app will be
          uninterrupted, error-free, or free of harmful components.
        </p>

        <h2>6. Limitation of liability</h2>
        <p>
          To the maximum extent permitted by law, the developer shall not be
          liable for any indirect, incidental, special, consequential, or
          punitive damages, or any loss of data or profits, arising from your use
          of or inability to use the app.
        </p>

        <h2>7. Changes</h2>
        <p>
          We may update the app and these Terms from time to time. Continued use
          of the app after changes become effective constitutes acceptance of the
          revised Terms.
        </p>

        <h2>8. Termination</h2>
        <p>
          This license is effective until terminated. Your rights under these
          Terms will terminate automatically if you fail to comply with them. Upon
          termination, you must stop using the app and delete it.
        </p>

        <h2>9. Governing law</h2>
        <p>
          These Terms are governed by the laws of the State of [Your State],
          United States, without regard to its conflict-of-laws principles.
        </p>

        <h2>10. Contact</h2>
        <p>
          Questions about these Terms? Email{" "}
          <a href="mailto:support@staxxx.app">support@staxxx.app</a>.
        </p>
      </main>
      <Footer />
    </>
  );
}
