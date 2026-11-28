declare module 'multer' {
  export interface DiskStorageOptions {
    destination?:
      | string
      | ((
          req: unknown,
          file: { originalname: string; mimetype: string },
          callback: (error: Error | null, destination: string) => void,
        ) => void);
    filename?: (
      req: unknown,
      file: { originalname: string; mimetype: string },
      callback: (error: Error | null, filename: string) => void,
    ) => void;
  }

  export function diskStorage(options: DiskStorageOptions): unknown;
}
