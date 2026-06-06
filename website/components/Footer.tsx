import Link from "next/link";

export default function Footer() {
  return (
    <footer>
      <div className="container footer-inner">
        <div className="muted">© {new Date().getFullYear()} Robert Hiles · staxxx</div>
        <div className="footer-links">
          <Link href="/privacy">Privacy</Link>
          <Link href="/terms">Terms</Link>
          <Link href="/support">Support</Link>
        </div>
      </div>
    </footer>
  );
}
