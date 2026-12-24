ALTER TABLE users

    MODIFY COLUMN bio VARCHAR(160) NULL,

    CHANGE COLUMN profile_image
        profile_image_url VARCHAR(2048) NULL,

    ADD COLUMN profile_image_public_id VARCHAR(255) NULL;