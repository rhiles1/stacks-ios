import Image from "next/image";
import Nav from "@/components/Nav";
import Footer from "@/components/Footer";
import AppStoreButton from "@/components/AppStoreButton";

const features = [
  {
    color: "var(--mint)",
    title: "One-tap controls",
    text: "Tap to drop the moving block. Easy to learn, endlessly hard to master.",
  },
  {
    color: "var(--blue)",
    title: "Clean 3D look",
    text: "Soft isometric blocks and a calm pastel palette. A joy to stare at.",
  },
  {
    color: "var(--lavender)",
    title: "Perfect combos",
    text: "Nail consecutive perfect drops to build a combo — and grow your blocks back.",
  },
  {
    color: "var(--pink)",
    title: "No ads, no tracking",
    text: "No accounts, no data collection. Just you and the tower.",
  },
];

const shots = ["01-start.png", "02-gameplay.png", "03-gameplay2.png"];

export default function Home() {
  return (
    <>
      <Nav />

      <header className="container hero">
        <div>
          <h1 className="display">staxxx</h1>
          <p className="tagline">Stack blocks, build it high.</p>
          <p className="lede">
            A beautifully simple stacking game. One perfectly-timed tap at a
            time — how high can you go?
          </p>
          <AppStoreButton />
        </div>
        <div className="hero-art">
          <div className="phone">
            <Image
              src="/screenshots/02-gameplay.png"
              alt="staxxx gameplay"
              width={1320}
              height={2868}
              priority
            />
          </div>
        </div>
      </header>

      <section id="features" className="container">
        <h2 className="section-title display">Simple. Addictive.</h2>
        <p className="section-sub">Everything you need, nothing you don&apos;t.</p>
        <div className="features">
          {features.map((f) => (
            <div className="card" key={f.title}>
              <div className="chip" style={{ background: f.color }} />
              <h3>{f.title}</h3>
              <p>{f.text}</p>
            </div>
          ))}
        </div>
      </section>

      <section className="container">
        <h2 className="section-title display">See it in motion</h2>
        <p className="section-sub">Clean drops. Sliced overhangs. A growing tower.</p>
        <div className="shots">
          {shots.map((s) => (
            <Image
              key={s}
              src={`/screenshots/${s}`}
              alt="staxxx screenshot"
              width={1320}
              height={2868}
            />
          ))}
        </div>
      </section>

      <section className="container cta">
        <p className="display">How high can you stack?</p>
        <AppStoreButton />
      </section>

      <Footer />
    </>
  );
}
