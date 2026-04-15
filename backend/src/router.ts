type Handler = (req: Request, params: Record<string, string>) => Response | Promise<Response>;

export class Router {
  private routes: Array<{ method: string; pattern: string; handler: Handler }> = [];

  get(pattern: string, handler: Handler): this {
    this.routes.push({ method: "GET", pattern, handler });
    return this;
  }

  handle(req: Request): Response | Promise<Response> {
    const pathname = new URL(req.url).pathname;
    for (const route of this.routes) {
      if (route.method === req.method && route.pattern === pathname) {
        return route.handler(req, {});
      }
    }
    return new Response(JSON.stringify({ error: "Not found", ok: false }), {
      status: 404,
      headers: { "Content-Type": "application/json" },
    });
  }
}

export function json<T>(data: T, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json", "Access-Control-Allow-Origin": "*" },
  });
}
