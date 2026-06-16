import type { Metadata } from "next";
import "./globals.css";
import { Geist } from "next/font/google";
import { cn } from "@/lib/utils";

const geist = Geist({ subsets: ["latin"], variable: "--font-sans" });

export const metadata: Metadata = {
  title: "myprojectclone-typescript",
  description: "myprojectclone-typescript monorepo template",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en" className={cn("font-sans", geist.variable)}>
      <body className="min-h-screen bg-gradient-to-b from-blue-50 via-slate-50 to-indigo-50 font-sans antialiased">
        <nav className="sticky top-0 z-10 border-b border-slate-200 bg-white/80 backdrop-blur px-8 py-4 flex items-center justify-between">
          <div className="flex items-baseline gap-2">
            <span className="rounded-full bg-primary/10 px-3 py-1 text-xs font-medium text-primary">
              TS Monorepo
            </span>
            <a href="/" className="font-semibold text-slate-900">
              Home
            </a>
            <a href="/health" className="text-slate-500 hover:text-primary transition-colors">
              Health
            </a>
          </div>
          <span className="text-xs text-slate-400">Seeded demo data &amp; health checks</span>
        </nav>
        <main className="px-8 py-6">{children}</main>
      </body>
    </html>
  );
}
