package vn.dktn.vts.validation;

import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;

/**
 * Validator for AtLeastOneIdentifier annotation.
 * Checks if at least one of email, username, or phone is provided.
 */
public class AtLeastOneIdentifierValidator implements ConstraintValidator<AtLeastOneIdentifier, Object> {

    @Override
    public boolean isValid(Object value, ConstraintValidatorContext context) {
        if (value == null) {
            return false;
        }

        try {
            String email = getFieldValue(value, "email");
            String username = getFieldValue(value, "username");
            String phone = getFieldValue(value, "phone");

            boolean hasEmail = email != null && !email.trim().isEmpty();
            boolean hasUsername = username != null && !username.trim().isEmpty();
            boolean hasPhone = phone != null && !phone.trim().isEmpty();

            return hasEmail || hasUsername || hasPhone;
        } catch (Exception e) {
            return false;
        }
    }

    private String getFieldValue(Object object, String fieldName) {
        try {
            var field = object.getClass().getDeclaredField(fieldName);
            field.setAccessible(true);
            Object value = field.get(object);
            return value != null ? value.toString() : null;
        } catch (NoSuchFieldException e) {
            // Field doesn't exist in this class, that's okay
            return null;
        } catch (Exception e) {
            return null;
        }
    }
}
