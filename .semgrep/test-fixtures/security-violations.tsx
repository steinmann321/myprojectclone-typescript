/**
 * Semgrep test fixtures for .semgrep/security.yml
 *
 * Each violation block is preceded by a `// ruleid:` annotation so this file
 * can be run with `semgrep --test` as well as a plain scan.
 * Each safe block is preceded by an `// ok` annotation.
 *
 * Intentional rule violations require specific biome-ignore suppressions;
 * blanket `biome-ignore lint:` is prohibited by the bypass-directives hook.
 *
 * This file lives in .semgrep/test-fixtures/ and is NOT scanned by any
 * semgrep hook (hooks target backend/src, frontend/*, e2e, shared/src).
 */

// ─── no-child-process ────────────────────────────────────────────────────────

// ruleid: no-child-process
import { exec } from "node:child_process";

// ─── no-eval ─────────────────────────────────────────────────────────────────

export function evalViolation(userInput: string): void {
  // ruleid: no-eval
  // biome-ignore lint/security/noGlobalEval: intentional semgrep test fixture
  eval(userInput);
}

// ok: safe alternative to eval
export function safeEvalAlternative(code: string): unknown {
  return JSON.parse(code);
}

// ─── no-new-function ─────────────────────────────────────────────────────────

// biome-ignore lint/complexity/noBannedTypes: intentional semgrep test fixture
export function newFunctionViolation(): Function {
  // ruleid: no-new-function
  return new Function("a", "return a + 1");
}

// ─── no-dangerous-inner-html ─────────────────────────────────────────────────

export function DangerousComponent({ html }: { html: string }) {
  // ruleid: no-dangerous-inner-html
  // biome-ignore lint/style/useNamingConvention: React's dangerouslySetInnerHTML API requires the __html key
  return <div dangerouslySetInnerHTML={{ __html: html }} />;
}

// ok: regular JSX without HTML injection
export function SafeComponent({ text }: { text: string }) {
  return <div>{text}</div>;
}

// ─── no-hardcoded-localhost ───────────────────────────────────────────────────

export function hardcodedLocalhostViolation(): string[] {
  // ruleid: no-hardcoded-localhost
  const apiUrl = "http://localhost:3501/api/users";
  // ruleid: no-hardcoded-localhost
  const httpsLocalhost = "https://localhost:3500/health";
  return [apiUrl, httpsLocalhost];
}

// ok: using an environment variable (the proper pattern)
export function safeUrlUsage(baseUrl: string): string {
  return `${baseUrl}/api/users`;
}

// ─── no-http-url ─────────────────────────────────────────────────────────────

export function httpExternalViolation(): string[] {
  // ruleid: no-http-url
  const stripeUrl = "http://api.stripe.com/v1/charges";
  // ruleid: no-http-url
  const webhookUrl = "http://example.com/webhook";
  return [stripeUrl, webhookUrl];
}

// ok: HTTPS is fine
export function safeHttps(): string {
  return "https://api.stripe.com/v1/charges";
}

// ok: localhost is excluded from no-http-url (handled by no-hardcoded-localhost)
export function localhostNotDoubleReported(): string {
  return "http://localhost:3000/api";
}

void exec;
