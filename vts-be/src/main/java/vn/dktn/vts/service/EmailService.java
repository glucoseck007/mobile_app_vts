package vn.dktn.vts.service;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

import java.io.UnsupportedEncodingException;

@Service
@RequiredArgsConstructor
@Slf4j
public class EmailService {

    private final JavaMailSender mailSender;

    @Value("${app.email.from}")
    private String fromEmail;

    @Value("${app.email.sender-name}")
    private String senderName;

    /**
     * Gửi email đơn giản (text)
     */
    public void sendSimpleEmail(String to, String subject, String text) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setFrom(fromEmail);
            message.setTo(to);
            message.setSubject(subject);
            message.setText(text);

            mailSender.send(message);
            log.info("Email sent successfully to: {}", to);
        } catch (Exception e) {
            log.error("Error sending email to: {}", to, e);
            throw new RuntimeException("Failed to send email", e);
        }
    }

    /**
     * Gửi email HTML
     */
    public void sendHtmlEmail(String to, String subject, String htmlContent) {
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");

            helper.setFrom(fromEmail, senderName);
            helper.setTo(to);
            helper.setSubject(subject);
            helper.setText(htmlContent, true);

            mailSender.send(message);
            log.info("HTML email sent successfully to: {}", to);
        } catch (MessagingException | UnsupportedEncodingException e) {
            log.error("Error sending HTML email to: {}", to, e);
            throw new RuntimeException("Failed to send HTML email", e);
        }
    }

    /**
     * Gửi email reset password
     */
    public void sendPasswordResetEmail(String to, String username, String resetToken) {
        String subject = "Đặt lại mật khẩu - VTS System";

        String htmlContent = buildPasswordResetEmailTemplate(username, resetToken);

        sendHtmlEmail(to, subject, htmlContent);
    }

    /**
     * Gửi email welcome sau khi đăng ký
     */
    public void sendWelcomeEmail(String to, String username) {
        String subject = "Chào mừng bạn đến với VTS System";

        String htmlContent = buildWelcomeEmailTemplate(username);

        sendHtmlEmail(to, subject, htmlContent);
    }

    /**
     * Template email reset password
     */
    private String buildPasswordResetEmailTemplate(String username, String resetToken) {
        return """
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="UTF-8">
                <title>Đặt lại mật khẩu</title>
            </head>
            <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
                <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
                    <h2 style="color: #2c3e50;">Đặt lại mật khẩu</h2>
                    
                    <p>Xin chào <strong>%s</strong>,</p>
                    
                    <p>Chúng tôi đã nhận được yêu cầu đặt lại mật khẩu cho tài khoản của bạn.</p>
                    
                    <p>Để đặt lại mật khẩu, vui lòng sử dụng mã token sau:</p>
                    
                    <div style="background-color: #f8f9fa; padding: 15px; border-radius: 5px; margin: 20px 0;">
                        <code style="font-size: 16px; font-weight: bold; color: #e74c3c;">%s</code>
                    </div>
                    
                    <p><strong>Lưu ý:</strong></p>
                    <ul>
                        <li>Mã token này chỉ có hiệu lực trong 1 giờ</li>
                        <li>Chỉ sử dụng được 1 lần duy nhất</li>
                        <li>Nếu bạn không yêu cầu đặt lại mật khẩu, vui lòng bỏ qua email này</li>
                    </ul>
                    
                    <hr style="border: none; border-top: 1px solid #eee; margin: 30px 0;">
                    
                    <p style="font-size: 12px; color: #666;">
                        Email này được gửi tự động từ hệ thống VTS. Vui lòng không phản hồi email này.
                    </p>
                </div>
            </body>
            </html>
            """.formatted(username, resetToken);
    }

    /**
     * Template email welcome
     */
    private String buildWelcomeEmailTemplate(String username) {
        return """
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="UTF-8">
                <title>Chào mừng</title>
            </head>
            <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
                <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
                    <h2 style="color: #27ae60;">Chào mừng bạn đến với VTS System!</h2>
                    
                    <p>Xin chào <strong>%s</strong>,</p>
                    
                    <p>Cảm ơn bạn đã đăng ký tài khoản tại hệ thống VTS. Tài khoản của bạn đã được tạo thành công!</p>
                    
                    <div style="background-color: #e8f5e8; padding: 15px; border-radius: 5px; margin: 20px 0;">
                        <p style="margin: 0;"><strong>Bước tiếp theo:</strong></p>
                        <ul style="margin: 10px 0;">
                            <li>Hoàn thiện thông tin cá nhân</li>
                            <li>Cập nhật thông tin giấy phép lái xe</li>
                            <li>Khám phá các tính năng của hệ thống</li>
                        </ul>
                    </div>
                    
                    <p>Nếu bạn có bất kỳ câu hỏi nào, vui lòng liên hệ với chúng tôi.</p>
                    
                    <hr style="border: none; border-top: 1px solid #eee; margin: 30px 0;">
                    
                    <p style="font-size: 12px; color: #666;">
                        Email này được gửi tự động từ hệ thống VTS. Vui lòng không phản hồi email này.
                    </p>
                </div>
            </body>
            </html>
            """.formatted(username);
    }
}
