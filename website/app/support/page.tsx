import Link from "next/link";
import type { Metadata } from "next";
import Footer from "@/components/Footer";

export const metadata: Metadata = {
  title: "Support — staxxx",
  description: "Get help with staxxx.",
};

export default function Support() {
  return (
    <>
      <main className="legal">
        <Link href="/" className="back-link">
          ← Back
        </Link>
        <h1 className="display">Support</h1>
        <p className="updated">We&apos;re happy to help.</p>

        <p>
          Have a question, bug report, or suggestion? Email us at{" "}
          <a href="mailto:support@staxxx.app">support@staxxx.app</a> and we&apos;ll
          get back to you.
        </p>

        <h2>How do I play?</h2>
        <p>
          A block slides back and forth at the top of the tower. Tap anywhere to
          drop it. Line it up with the block below to keep it whole — any overhang
          gets sliced off, making the next block smaller. Stack as high as you can!
        </p>

        <h2>What are perfect drops?</h2>
        <p>
          Land a block dead-center and it counts as a &ldquo;perfect.&rdquo; String
          several perfects together and your blocks start growing back, giving you
          more room to keep the run going.
        </p>

        <h2>How do I turn off the sound?</h2>
        <p>
          Tap the speaker icon in the top-right corner of the game to mute or
          unmute music and sound effects.
        </p>

        <h2>Is my data collected?</h2>
        <p>
          No. staxxx collects no personal data. Your best score is stored only on
          your device. See our <Link href="/privacy">Privacy Policy</Link>.
        </p>
      </main>
      <Footer />
    </>
  );
}
