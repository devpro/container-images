# Next portal

This is a [Next.js](https://nextjs.org) project bootstrapped with [`create-next-app`](https://nextjs.org/docs/app/api-reference/cli/create-next-app).

It is vulnerable on purpose, for security workshops: Next.js 16.0.6 and React 19.2.0 stay pinned, and a scan finding on them is expected.

<!--
Created with:
npx create-next-app@16.0.6 nextportal
-->

## File organization

```txt
your-app/
├── data/dashboard.yaml        ← data, edit freely
├── lib/data.ts                ← data service (swap source here) - single source of truth for data fetching
├── app/page.tsx               ← Server Component (thin shell) - it calls getDashboardData() and passes the result as a prop
├── app/dashboard.tsx          ← Client Component (all the UI) - receives typed data as props, handles all the interactivity
└── global.d.ts
```

<!--
Every function is already async, so when ready for a DB replace loadYaml() (and remove js-yaml, @types/js-yaml from packages)
-->

## Getting Started

First, run the development server:

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) with your browser to see the result.

You can start editing the page by modifying `app/page.tsx`.
The page auto-updates as you edit the file.

This project uses [`next/font`](https://nextjs.org/docs/app/building-your-application/optimizing/fonts) to automatically optimize and load [Geist](https://vercel.com/font), a new font family for Vercel.

## Learn More

To learn more about Next.js, take a look at the following resources:

- [Next.js Documentation](https://nextjs.org/docs) - learn about Next.js features and API.
- [Learn Next.js](https://nextjs.org/learn) - an interactive Next.js tutorial.

You can check out [the Next.js GitHub repository](https://github.com/vercel/next.js) - your feedback and contributions are welcome!

## Deployment

Build the container image:

```bash
docker build -t ghcr.io/devpro/nextportal:0.1.0 .
```

Test the image:

```bash
docker run --rm --name nextportal -p 3000:3000 ghcr.io/devpro/nextportal:0.1.0
```

Open the local website:

```bash
echo http://localhost:3000
```

Login container image registry (GitHub packages, with a classic personal access token with write:packages permissions)

```bash
docker login ghcr.io
```

Publish the image:

```bash
docker push ghcr.io/devpro/nextportal:0.1.0
```

Make sure the package is public, from the GitHub profile.

<!--
trivy image ghcr.io/devpro/nextportal:0.1.0
-->
