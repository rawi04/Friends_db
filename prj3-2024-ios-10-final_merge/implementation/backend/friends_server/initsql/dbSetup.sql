-- The admin user only owns the default images. Its password is not a valid
-- hash, so nobody can log in as admin.
INSERT INTO "User" (username, password, email) 
VALUES
    ('admin', '!login-disabled', 'admin@example.com')
ON CONFLICT (username) DO NOTHING;

WITH admin AS (
    SELECT id FROM "User" WHERE username = 'admin'
)
INSERT INTO "image" (url, description, "userId") VALUES
    ('friends_server/files/defaultProfilePic.jpg', 'Default profile picture', (SELECT id FROM admin)),
    ('friends_server/files/defaultHeaderPic.png', 'Default header picture', (SELECT id FROM admin))
ON CONFLICT (id) DO NOTHING;
