export const DOMAIN_EVENTS = {
  OCCUPANCY_CREATED: 'occupancy.created',
  OCCUPANCY_APPROVED: 'occupancy.approved',
  OCCUPANCY_CANCELLED: 'occupancy.cancelled',
  ROOM_COUNT_CHANGED: 'room.count_changed',
  INVOICE_ISSUED: 'invoice.issued',
  INVOICE_PAID: 'invoice.paid',
  REFUND_COMPLETED: 'refund.completed',
  DAMAGE_REPORT_CREATED: 'damage_report.created',
  DAMAGE_REPORT_RESOLVED: 'damage_report.resolved',
  GUEST_OVERNIGHT_CHARGED: 'guest.overnight_charged',
} as const;

export type DomainEventName =
  (typeof DOMAIN_EVENTS)[keyof typeof DOMAIN_EVENTS];
