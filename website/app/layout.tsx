import type { Metadata, Viewport } from "next";
import { Baloo_2, Nunito } from "next/font/google";
import "./globals.css";

const display = Baloo_2({
  subsets: ["latin"],
  weight: ["500", "700", "800"],
  variable: "--font-display",
  display: "swap",
});

const body = Nunito({
  subsets: ["latin"],
  weight: ["400", "600", "700", "800"],
  variable: "--font-body",
  display: "swap",
});

const SITE_URL = "https://staxxx.app";

export const metadata: Metadata = {
  metadataBase: new URL(SITE_URL),
  title: "staxxx — stack blocks, build it high",
  description:
    "A beautifully simple block-stacking game for iPhone and iPad. One tap, perfect timing — how high can you stack?",
  icons: { icon: "/icon.png", apple: "/icon.png" },
  openGraph: {
    title: "staxxx — stack blocks, build it high",
    description:
      "A beautifully simple block-stacking game for iPhone and iPad. One tap, perfect timing — how high can you stack?",
    url: SITE_URL,
    siteName: "staxxx",
    images: [{ url: "/icon.png", width: 1024, height: 1024 }],
    type: "website",
  },
};

export const viewport: Viewport = {
  themeColor: "#ded9d3",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className={`${display.variable} ${body.variable}`}>
      <body>{children}</body>
    </html>
  );
}
