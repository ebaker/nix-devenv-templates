import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  cacheComponents: true,
  output: "standalone", // a small self-contained server for the Docker image
  partialPrefetching: true,
  poweredByHeader: false,
};

export default nextConfig;
