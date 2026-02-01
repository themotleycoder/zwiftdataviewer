# Pre-Release Checklist

Use this checklist before making the repository public.

## ✅ Security & Privacy

- [x] No secrets committed to git
- [x] `lib/secrets.dart` in `.gitignore`
- [x] Example configuration file exists (`lib/secrets.dart.example`)
- [x] Build scripts with credentials excluded from git
- [x] CI/CD checks for hardcoded secrets
- [ ] Final scan: `git log -p | grep -i "secret\|password\|key" | grep -v "example"`

## ✅ Documentation

- [x] README.md complete and accurate
- [x] LICENSE file present (MIT)
- [x] CONTRIBUTING.md exists
- [x] SECURITY.md exists
- [x] SETUP.md exists
- [x] All README links verified (no 404s)
- [x] API credentials setup instructions clear

## ✅ Code Quality

- [x] CI/CD workflows configured and tested
- [x] Code formatted (`flutter format .`)
- [x] No analyzer warnings (`flutter analyze`)
- [x] Tests passing (`flutter test`)
- [x] Clean commit history

## ✅ Legal & Licensing

- [x] MIT License in place
- [x] Attribution for third-party code
- [x] Dependencies properly licensed

## ✅ Repository Configuration

### Before Making Public:

1. **Repository Settings**
   - [ ] Repository description set
   - [ ] Topics/tags added (flutter, dart, strava, zwift, cycling)
   - [ ] Website URL set (if applicable)
   - [ ] Default branch set to `main`

2. **GitHub Features**
   - [ ] Issues enabled
   - [ ] Discussions enabled (optional)
   - [ ] Wiki disabled (use docs/ instead)
   - [ ] Projects disabled (use GitHub Projects separately)

3. **Branch Protection** (recommended after public)
   - [ ] Require PR reviews for `main` branch
   - [ ] Require status checks to pass
   - [ ] Require conversation resolution

4. **Secrets Configuration**
   - [ ] Add `CODECOV_TOKEN` (from codecov.io)
   - [ ] Add `STRAVA_CLIENT_ID` (optional - for release builds)
   - [ ] Add `STRAVA_CLIENT_SECRET` (optional - for release builds)

5. **Integrations**
   - [ ] Sign up for Codecov.io and connect repository
   - [ ] Verify Dependabot is enabled

## 📋 Final Steps

1. **Commit all changes**
   ```bash
   git add .
   git commit -m "chore: prepare for public release

   - Update CI/CD workflows to v4
   - Add code coverage reporting
   - Add release automation
   - Add PR labeling
   - Fix documentation links
   - Update Flutter version to 3.28.0"
   git push origin main
   ```

2. **Test CI/CD**
   - [ ] Push to GitHub and verify all workflows pass
   - [ ] Check that security scan completes successfully
   - [ ] Verify build artifacts are created

3. **Make Repository Public**
   - Go to Settings → General → Danger Zone
   - Click "Change repository visibility"
   - Select "Public"
   - Confirm the change

4. **Post-Release Tasks**
   - [ ] Add repository to your GitHub profile
   - [ ] Share on social media (optional)
   - [ ] Monitor initial issues/PRs
   - [ ] Watch for Dependabot PRs next Monday

## 🔍 Pre-Flight Security Check

Run this command to do a final check for any secrets:

```bash
# Check for common secret patterns
git log --all -p | grep -E "(api_key|apikey|secret|password|token|credential)" -i | grep -v "example" | head -20

# Check current files
grep -r "AIza[0-9A-Za-z-_]\{35\}" --exclude-dir=".git" --exclude="*.example" .
grep -rE "[0-9a-f]{40}" --exclude-dir=".git" --exclude="*.example" lib/
```

If any secrets are found, they must be removed from git history before going public.

## ⚠️ Emergency: Secrets Were Committed

If you accidentally committed secrets:

1. **Revoke all exposed credentials immediately**
   - Strava API: https://www.strava.com/settings/api
   - Google Cloud: https://console.cloud.google.com/apis/credentials

2. **Remove from git history**
   ```bash
   # Use BFG Repo-Cleaner or git-filter-repo
   git filter-repo --path lib/secrets.dart --invert-paths
   git push --force
   ```

3. **Generate new credentials** before going public

## 📊 Success Metrics

After going public, monitor:

- Stars and forks
- Issues opened and resolved
- PRs submitted
- CI/CD success rate
- Code coverage trends
- Community engagement

---

**Last Updated**: 2026-02-01

**Status**: Ready for public release ✅

Delete this file after successfully going public, or keep it for future reference.
