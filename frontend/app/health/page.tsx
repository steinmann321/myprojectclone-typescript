import { Badge } from "@/components/ui/badge";
import type { ApiResult, HealthStatus } from "@myproject/shared";

async function getHealth(): Promise<HealthStatus> {
  const backendUrl = process.env.BACKEND_URL ?? "http://localhost:3001";
  const res = await fetch(`${backendUrl}/api/health`, { cache: "no-store" });
  const result: ApiResult<HealthStatus> = await res.json();
  if (!result.ok) throw new Error(result.error);
  return result.data;
}

const statusColors: Record<HealthStatus["status"], string> = {
  ok: "bg-green-100 text-green-800",
  degraded: "bg-yellow-100 text-yellow-800",
  down: "bg-red-100 text-red-800",
};

export default async function HealthPage() {
  const health = await getHealth();
  return (
    <div className="p-8 max-w-xl">
      <h1 className="text-3xl font-bold mb-6">System Health</h1>

      <div className="border rounded-lg p-6 space-y-4">
        <div className="flex items-center gap-3">
          <span className="font-medium">Status</span>
          <span
            className={`text-xs px-2 py-1 rounded-full font-medium ${statusColors[health.status]}`}
          >
            {health.status.toUpperCase()}
          </span>
        </div>

        {/* This text is inserted by the DB fixture and served end-to-end */}
        <p className="text-gray-700 leading-relaxed">{health.message}</p>

        <div className="text-sm text-gray-400 space-y-1 border-t pt-4">
          <p>Version: {health.version}</p>
          <p>Checked: {new Date(health.timestamp).toLocaleString()}</p>
        </div>
      </div>
    </div>
  );
}
