// Visitor counts (Google Analytics) for the project pages on this site: <script src="/ga.js" defer></script>.
// Does nothing on any other host, so copies and local runs are never counted.
// Same property and privacy settings as src/lib/analytics.ts.
if (location.hostname === 'ritesh-dhekane.github.io' && !window.gtag) {
  const id = 'G-9KZST70QGT'
  window.dataLayer = window.dataLayer || []
  window.gtag = function () {
    window.dataLayer.push(arguments)
  }
  gtag('js', new Date())
  gtag('config', id, { allow_google_signals: false, allow_ad_personalization_signals: false })
  const s = document.createElement('script')
  s.async = true
  s.src = 'https://www.googletagmanager.com/gtag/js?id=' + id
  document.head.appendChild(s)
}
