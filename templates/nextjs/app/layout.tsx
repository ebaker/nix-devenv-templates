import type { Metadata } from "next";

export const metadata: Metadata = {
  description: "A Next.js app with Postgres",
  title: "My project",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
