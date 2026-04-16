export interface User {
  id: string;
  email: string;
  name: string;
  createdAt: string; // ISO 8601
  role: "admin" | "member" | "viewer";
}

export interface CreateUserInput {
  email: string;
  name: string;
  role: User["role"];
}

export interface ApiResponse<T> {
  data: T;
  ok: true;
}
export interface ApiError {
  error: string;
  ok: false;
}
export type ApiResult<T> = ApiResponse<T> | ApiError;
