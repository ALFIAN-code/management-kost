export interface PaginationMeta {
  page: number;
  limit: number;
  total: number;
  totalPages: number;
}

export interface ApiResponseEnvelope<T = unknown> {
  status: boolean;
  message: string;
  data: T | null;
  meta?: PaginationMeta;
  errors?: Record<string, string[]>;
}

export interface PaginatedPayload<T> {
  items: T[];
  meta: PaginationMeta;
}
