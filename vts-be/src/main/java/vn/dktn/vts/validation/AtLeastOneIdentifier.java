package vn.dktn.vts.validation;

import jakarta.validation.Constraint;
import jakarta.validation.Payload;

import java.lang.annotation.*;

/**
 * Validates that at least one identifier (email, username, or phone) is
 * provided.
 * Apply this annotation at class level on request DTOs.
 */
@Documented
@Constraint(validatedBy = AtLeastOneIdentifierValidator.class)
@Target({ ElementType.TYPE })
@Retention(RetentionPolicy.RUNTIME)
public @interface AtLeastOneIdentifier {
    String message() default "At least one of email, username, or phone is required";

    Class<?>[] groups() default {};

    Class<? extends Payload>[] payload() default {};
}
