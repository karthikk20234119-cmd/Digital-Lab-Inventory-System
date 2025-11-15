const twilio = require('twilio');
const config = require('../config/config');

let twilioClient = null;

if (config.sms.twilioAccountSid && config.sms.twilioAuthToken) {
  twilioClient = twilio(config.sms.twilioAccountSid, config.sms.twilioAuthToken);
}

// Send SMS
exports.sendSMS = async (to, message) => {
  try {
    if (!twilioClient) {
      console.log('SMS service not configured. SMS would be sent to:', to);
      console.log('Message:', message);
      return { success: true, message: 'SMS logged (Twilio not configured)' };
    }

    const result = await twilioClient.messages.create({
      body: message,
      to,
      from: config.sms.twilioPhoneNumber
    });

    return { 
      success: true, 
      message: 'SMS sent successfully',
      sid: result.sid 
    };
  } catch (error) {
    console.error('SMS sending error:', error);
    throw new Error(`Failed to send SMS: ${error.message}`);
  }
};

// Send notification SMS
exports.sendNotificationSMS = async (user, notification) => {
  if (!user.phone) {
    throw new Error('User phone number not found');
  }

  const message = `${notification.title}\n\n${notification.message}`;
  return await this.sendSMS(user.phone, message);
};

