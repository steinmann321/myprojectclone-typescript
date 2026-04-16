import type { Metadata } from "next";
import "./globals.css";
import { cn } from "@/lib/utils";
import { Geist } from "next/font/google";

const geist = Geist({ subsets: ["latin"], variable: "--font-sans" });

export const metadata: Metadata = {
  title: "myproject",
  description: "myproject monorepo template",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en" className={cn("font-sans", geist.variable)}>
      <body className="min-h-screen bg-background font-sans antialiased">
        <nav className="border-b px-8 py-4 flex gap-6">
          <a href="/" className="font-semibold">
            Home
          </a>
          <a href="/health" className="text-gray-500 hover:text-gray-900">
            Health
          </a>
        </nav>
        <main>{children}</main>
      </body>
    </html>
  );
}
