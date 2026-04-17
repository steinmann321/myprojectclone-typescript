import type { ApiResult, User } from "@myproject/shared";
import { Button } from "@/components/ui/button";
import { env } from "@/lib/env";

async function getUsers(): Promise<User[]> {
  const backendUrl = env.BACKEND_URL;
  const res = await fetch(`${backendUrl}/api/users`, { cache: "no-store" });
  const result: ApiResult<User[]> = await res.json();
  if (!result.ok) {
    throw new Error(result.error);
  }
  return result.data;
}

export default async function HomePage() {
  const users = await getUsers();
  return (
    <div className="p-8">
      <h1 className="text-3xl font-bold mb-6">Users</h1>
      <div className="flex gap-4 mb-8">
        <Button>Add User</Button>
        <Button variant="outline">Export</Button>
      </div>
      <ul className="space-y-2">
        {users.map((user: User) => (
          <li key={user.id} className="border rounded-lg p-4 flex justify-between items-center">
            <div>
              <p className="font-medium">{user.name}</p>
              <p className="text-sm text-gray-500">{user.email}</p>
            </div>
            <span className="text-xs px-2 py-1 rounded-full bg-gray-100">{user.role}</span>
          </li>
        ))}
      </ul>
    </div>
  );
}
