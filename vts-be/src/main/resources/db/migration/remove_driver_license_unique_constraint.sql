-- Migration script for Multiple Driver Licenses feature
-- Removes the unique constraint on user_profile_id to allow multiple driver licenses per user

-- Step 1: Drop the foreign key constraint first
ALTER TABLE driver_licenses DROP FOREIGN KEY FKgdcd3b0npj49ymnsx29cxkexi;

-- Step 2: Drop the unique index
ALTER TABLE driver_licenses DROP INDEX UKbgquo2kat93jye41410dlm62n;

-- Step 3: Add back the foreign key constraint (without unique)
ALTER TABLE driver_licenses ADD CONSTRAINT FKgdcd3b0npj49ymnsx29cxkexi 
    FOREIGN KEY (user_profile_id) REFERENCES user_profile(id);

-- Step 4: Add a regular index for performance (optional but recommended)
CREATE INDEX idx_driver_license_user_profile ON driver_licenses(user_profile_id);
