# Configuration Files

## Security Notice
**IMPORTANT**: Never commit `prod.json` with real API URLs to git!

## Setup

1. Copy `prod.json.example` to `prod.json`:
   ```bash
   cp config/prod.json.example config/prod.json
   ```

2. Edit `config/prod.json` with your actual production API URL:
   ```json
   {
     "FLAVOR": "production",
     "API_BASE_URL": "https://your-actual-production-api.com/api",
     "ENABLE_HTTP_LOGGING": "false",
     "ALLOW_BAD_CERTIFICATES": "false"
   }
   ```

3. The `prod.json` file is already in `.gitignore` and will not be committed.

## Files

- `dev.json` - Development configuration (safe to commit)
- `prod.json.example` - Template for production (safe to commit)
- `prod.json` - **ACTUAL production config (NEVER commit!)**

## Building

### Development build:
```bash
flutter build apk --dart-define-from-file=config/dev.json
```

### Production build:
```bash
flutter build apk --release --dart-define-from-file=config/prod.json
```

### VS Code:
Update `.vscode/launch.json` to use these config files.
