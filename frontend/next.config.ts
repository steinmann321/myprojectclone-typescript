import type { NextConfig } from "next";

const backendUrl = process.env.BACKEND_URL ?? "http://localhost:3501";

const nextConfig: NextConfig = {
  reactStrictMode: true,
  // BYPASS-JUSTIFICATION: Next.js 15 requires rewrites() to be declared async to satisfy the framework type signature; no await expression is needed because the return value is computed synchronously.
  // biome-ignore lint/suspicious/useAwait: Next.js 15 rewrites() return type is Promise; no await needed as result is computed synchronously
  async rewrites() {
    return [{ source: "/api/:path*", destination: `${backendUrl}/api/:path*` }];
  },
};

export default nextConfig;
