-- Migration script for Enterprise User management feature
-- Adds manager_id to users table for enterprise user management
-- Adds enterprise_owner_id to vehicles table for enterprise-owned vehicles

-- Add manager_id column to users table
ALTER TABLE users ADD COLUMN manager_id BIGINT NULL;

-- Add foreign key constraint for manager_id
ALTER TABLE users ADD CONSTRAINT fk_user_manager 
    FOREIGN KEY (manager_id) REFERENCES users(id);

-- Create index for faster lookups
CREATE INDEX idx_users_manager_id ON users(manager_id);

-- Add enterprise_owner_id column to vehicles table
ALTER TABLE vehicles ADD COLUMN enterprise_owner_id BIGINT NULL;

-- Add foreign key constraint for enterprise_owner_id
ALTER TABLE vehicles ADD CONSTRAINT fk_vehicle_enterprise_owner 
    FOREIGN KEY (enterprise_owner_id) REFERENCES users(id);

-- Create index for faster lookups
CREATE INDEX idx_vehicles_enterprise_owner ON vehicles(enterprise_owner_id);
