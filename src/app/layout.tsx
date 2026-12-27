import type { Metadata, Viewport } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: {
    default: "Vorqara Academy | Learn. Enable. Certify.",
    template: "%s | Vorqara Academy",
  },
  description:
    "Professional sales, pre-sales, technical and partner enablement for the Vorqara cybersecurity ecosystem.",
  applicationName: "Vorqara Academy",
  metadataBase: new URL("https://academy.vorqara.com"),
  openGraph: {
    title: "Vorqara Academy",
    description: "Learn. Enable. Certify.",
    siteName: "Vorqara Academy",
    type: "website",
  },
  icons: { icon: "/brand/vorqara-favicon.svg", shortcut: "/brand/vorqara-favicon.svg" },
  robots: { index: true, follow: true },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#07111f",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}