import Script from "next/script";

// bodysignals.org — GA4 Measurement ID
const GA_ID = "G-65FNTMWVGX";

export function GoogleAnalytics() {
  // Safety guard: renders nothing if the ID is missing/placeholder.
  if (!GA_ID || GA_ID.includes("XXX")) return null;
  return (
    <>
      <Script
        src={`https://www.googletagmanager.com/gtag/js?id=${GA_ID}`}
        strategy="afterInteractive"
      />
      <Script id="ga4-init" strategy="afterInteractive">
        {`window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments);}gtag('js',new Date());gtag('config','${GA_ID}');`}
      </Script>
    </>
  );
}
