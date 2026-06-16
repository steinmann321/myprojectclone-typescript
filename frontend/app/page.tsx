import type { User } from "@myprojectclone-typescript/shared";
import { Button } from "@/components/ui/button";
import { getUsers } from "@/lib/api";

export default async function HomePage() {
  const users = await getUsers();
  return (
    <div className="mx-auto max-w-5xl space-y-8">
      <header className="flex items-center justify-between pt-4">
        <div>
          <p className="text-xs font-medium uppercase tracking-[0.2em] text-primary">
            Team Overview
          </p>
          <h1 className="mt-2 text-3xl font-bold text-slate-900">Users</h1>
          <p className="mt-1 text-sm text-slate-500">
            A small, seeded dataset to validate your backend ↔ frontend flow.
          </p>
        </div>
        <div className="flex gap-3">
          <Button size="sm" variant="outline">
            Export
          </Button>
          <Button size="sm">Add User</Button>
        </div>
      </header>

      <section className="grid gap-4 md:grid-cols-3">
        <div className="rounded-xl bg-white/80 p-4 shadow-sm ring-1 ring-slate-100">
          <p className="text-xs font-medium text-slate-500">Total users</p>
          <p className="mt-2 text-2xl font-semibold text-slate-900">{users.length}</p>
        </div>
        <div className="rounded-xl bg-gradient-to-br from-primary/10 via-blue-50 to-sky-50 p-4 shadow-sm ring-1 ring-primary/10">
          <p className="text-xs font-medium text-primary">Admins</p>
          <p className="mt-2 text-2xl font-semibold text-primary">
            {users.filter((u) => u.role === "admin").length}
          </p>
        </div>
        <div className="rounded-xl bg-gradient-to-br from-accent/10 via-rose-50 to-fuchsia-50 p-4 shadow-sm ring-1 ring-accent/10">
          <p className="text-xs font-medium text-accent">Members</p>
          <p className="mt-2 text-2xl font-semibold text-rose-600">
            {users.filter((u) => u.role !== "admin").length}
          </p>
        </div>
      </section>

      <section className="rounded-xl bg-white/90 p-4 shadow-sm ring-1 ring-slate-100">
        <div className="mb-3 flex items-center justify-between">
          <h2 className="text-sm font-semibold text-slate-900">User list</h2>
          <span className="text-xs text-slate-400">Seeded demo data</span>
        </div>
        <ul className="divide-y divide-slate-100">
          {users.map((user: User) => (
            <li
              key={user.id}
              className="flex items-center justify-between gap-4 py-3 first:pt-0 last:pb-0"
            >
              <div>
                <p className="font-medium text-slate-900">{user.name}</p>
                <p className="text-sm text-slate-500">{user.email}</p>
              </div>
              <span className="inline-flex items-center rounded-full bg-blue-50 px-2.5 py-1 text-xs font-medium text-blue-700">
                {user.role}
              </span>
            </li>
          ))}
        </ul>
      </section>
    </div>
  );
}
