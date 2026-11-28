export const NOTIFICATION_CHANNEL_PORT = Symbol('NOTIFICATION_CHANNEL_PORT');

export type NotificationChannelType = 'whatsapp' | 'email';

export interface SendNotificationInput {
  channel: NotificationChannelType;
  recipient: string;
  subject?: string;
  message: string;
}

export interface NotificationChannelPort {
  send(input: SendNotificationInput): Promise<{ delivered: boolean; externalId?: string }>;
}
