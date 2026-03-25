import { defineConfig } from 'vitepress'

export default defineConfig({
  // Base URL for GitLab Pages project: https://cdlr75.gitlab.io/trocos/
  // Update this if a custom domain is configured later.
  base: '/trocos/',

  // VitePress writes to public-site/ (avoids conflict with Rails' public/ directory).
  // The GitLab Pages CI job renames public-site/ → public/ before declaring the artifact.
  outDir: '../public-site',

  head: [
    ['link', { rel: 'icon', href: '/trocos/logo.svg', type: 'image/svg+xml' }],
  ],

  locales: {
    root: {
      label: 'English',
      lang: 'en-US',
      title: 'TrocOS',
      description: 'An open-source, self-hosted time banking platform for communities.',
      themeConfig: {
        nav: [
          { text: 'How it works', link: '/how-it-works' },
          { text: 'Hosting', link: '/hosting/' },
          { text: 'OAuth Setup', link: '/oauth' },
          { text: 'Contribute', link: '/contribute' },
        ],
        sidebar: {
          '/hosting/': [
            {
              text: 'Hosting',
              items: [
                { text: 'Overview', link: '/hosting/' },
                { text: 'Scalingo', link: '/hosting/scalingo' },
                { text: 'Heroku', link: '/hosting/heroku' },
                { text: 'Kamal', link: '/hosting/kamal' },
              ],
            },
          ],
        },
      },
    },

    fr: {
      label: 'Français',
      lang: 'fr-FR',
      link: '/fr/',
      title: 'TrocOS',
      description: 'Une plateforme de banque de temps open-source et auto-hébergée pour les communautés.',
      themeConfig: {
        nav: [
          { text: 'Comment ça marche', link: '/fr/how-it-works' },
          { text: 'Hébergement', link: '/fr/hosting/' },
          { text: 'OAuth', link: '/fr/oauth' },
          { text: 'Contribuer', link: '/fr/contribute' },
        ],
        sidebar: {
          '/fr/hosting/': [
            {
              text: 'Hébergement',
              items: [
                { text: 'Vue d\'ensemble', link: '/fr/hosting/' },
                { text: 'Scalingo', link: '/fr/hosting/scalingo' },
                { text: 'Heroku', link: '/fr/hosting/heroku' },
                { text: 'Kamal', link: '/fr/hosting/kamal' },
              ],
            },
          ],
        },
      },
    },
  },

  themeConfig: {
    logo: '/logo.svg',
    socialLinks: [
      { icon: 'gitlab', link: 'https://gitlab.com/cdlr75/trocos' },
    ],
    footer: {
      message: 'Released under the AGPL-3.0 License.',
    },
  },
})
