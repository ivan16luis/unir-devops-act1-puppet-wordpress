# Mask credential values in report snippets (line numbers are preserved)
s/^([$](db_password|admin_pass)[[:space:]]*=[[:space:]]*)'[^']*'/\1'********'/
s/(define\( '(AUTH|SECURE_AUTH|LOGGED_IN|NONCE)_(KEY|SALT)',[[:space:]]*)'[^']*'/\1'********'/
