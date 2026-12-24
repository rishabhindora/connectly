CREATE TABLE followers (
    id INT AUTO_INCREMENT PRIMARY KEY,

    follower_id INT NOT NULL,

    following_id INT NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_followers_follower
        FOREIGN KEY (follower_id)
        REFERENCES users(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_followers_following
        FOREIGN KEY (following_id)
        REFERENCES users(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT uq_follower_following
        UNIQUE (follower_id, following_id),

    CONSTRAINT chk_no_self_follow
        CHECK (follower_id <> following_id)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE hashtags (
    id INT AUTO_INCREMENT PRIMARY KEY,

    name VARCHAR(100) NOT NULL UNIQUE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE post_hashtags (
    post_id INT NOT NULL,

    hashtag_id INT NOT NULL,

    PRIMARY KEY (post_id, hashtag_id),

    CONSTRAINT fk_post_hashtags_post
        FOREIGN KEY (post_id)
        REFERENCES posts(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_post_hashtags_hashtag
        FOREIGN KEY (hashtag_id)
        REFERENCES hashtags(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;