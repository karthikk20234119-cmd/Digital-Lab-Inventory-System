const sgMail = require('@sendgrid/mail');
const config = require('../config/config');

if (config.email.sendgridApiKey) {
  sgMail.setApiKey(config.email.sendgridApiKey);
}

// Send email
exports.sendEmail = async (to, subject, html, text = '') => {
  try {
    if (!config.email.sendgridApiKey) {
      console.log('Email service not configured. Email would be sent to:', to);
      console.log('Subject:', subject);
      console.log('Body:', text || html);
      return { success: true, message: 'Email logged (SendGrid not configured)' };
    }

    const msg = {
      to,
      from: config.email.from,
      subject,
      text: text || html.replace(/<[^>]*>/g, ''),
      html
    };

    await sgMail.send(msg);
    return { success: true, message: 'Email sent successfully' };
  } catch (error) {
    console.error('Email sending error:', error);
    throw new Error(`Failed to send email: ${error.message}`);
  }
};

// Send notification email
exports.sendNotificationEmail = async (user, notification) => {
  const html = `
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
      <h2 style="color: #333;">${notification.title}</h2>
      <p style="color: #666; line-height: 1.6;">${notification.message}</p>
      <p style="color: #999; font-size: 12px; margin-top: 20px;">
        This is an automated notification from the Lab Inventory System.
      </p>
    </div>
  `;

  return await this.sendEmail(
    user.email,
    notification.title,
    html
  );
};

