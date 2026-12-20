/**
 * Settings and secrets. They used to live in Firebase (paid Blaze plan);
 * now they are plain environment variables set in the Netlify dashboard
 * (Site configuration > Environment variables). Same names as before.
 */
export interface Param {
  readonly name: string;
  value(): string;
}

export function defineSecret(name: string): Param {
  return { name, value: () => process.env[name] ?? "" };
}

export function defineString(name: string, opts: { default?: string; description?: string } = {}): Param {
  return { name, value: () => process.env[name] || opts.default || "" };
}
