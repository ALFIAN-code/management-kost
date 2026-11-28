export const PAYMENT_GATEWAY_PORT = Symbol('PAYMENT_GATEWAY_PORT');

export interface CreateSnapTransactionInput {
  orderId: string;
  grossAmount: number;
  customerName: string;
  customerEmail: string;
  itemName: string;
}

export interface SnapTransactionResult {
  token: string;
  redirectUrl: string;
}

export interface PaymentGatewayPort {
  createSnapTransaction(
    input: CreateSnapTransactionInput,
  ): Promise<SnapTransactionResult>;
  verifyWebhookSignature(payload: {
    orderId: string;
    statusCode: string;
    grossAmount: string;
    signatureKey: string;
  }): boolean;
}
