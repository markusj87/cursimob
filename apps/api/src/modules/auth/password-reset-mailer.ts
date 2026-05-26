export interface PasswordResetMailer {
  sendPasswordReset(input: {
    email: string;
    resetUrl: string;
  }): Promise<void>;
}

/** Logs reset links locally — used in development and tests. */
export class ConsolePasswordResetMailer implements PasswordResetMailer {
  async sendPasswordReset(input: {
    email: string;
    resetUrl: string;
  }): Promise<void> {
    console.info(
      JSON.stringify({
        type: "password_reset_email",
        to: input.email,
        resetUrl: input.resetUrl,
      }),
    );
  }
}

/** Captures outbound reset emails for unit tests. */
export class CapturingPasswordResetMailer implements PasswordResetMailer {
  readonly sent: Array<{ email: string; resetUrl: string }> = [];

  async sendPasswordReset(input: {
    email: string;
    resetUrl: string;
  }): Promise<void> {
    this.sent.push({ email: input.email, resetUrl: input.resetUrl });
  }
}

export function createPasswordResetMailer(): PasswordResetMailer {
  return new ConsolePasswordResetMailer();
}
