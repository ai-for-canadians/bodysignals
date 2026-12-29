import Script from "next/script";

// bodysignals.org — replace with the real GA4 Measurement ID from analytics.google.com
const GA_ID = "G-XXXXXXX";

export function GoogleAnalytics() {
  // Safety guard: renders nothing until a real ID is set, so this is safe to merge/deploy early.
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
