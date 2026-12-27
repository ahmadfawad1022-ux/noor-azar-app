# Odoo native signup integration — candidate only

This folder contains a deployment proposal for the existing Odoo addon. It is
not installed on the live Odoo server. Do not run an upgrade or copy files to
production until the patch has been reviewed and backed up.

## Intended behavior

The website and Flutter app must use one Odoo account-creation workflow.
Odoo's existing `res.users.signup()` / native signup flow remains the only
account creator. The mobile endpoint must call that same flow; it must not
create `res.users`, `res.partner`, or `noor.azar.registration` records by
independent ORM writes.

Keep `/registry/register` available as a compatibility route until the new
native signup form and mobile flow have passed staging/review. The route can
then be retired in a separate approved change.

## Mobile endpoint contract

Proposed route: `POST /api/v1/auth/signup` (Odoo JSON-RPC, public, no session
required). This is a proposed contract and must be implemented in the addon
before the Flutter app's registration call can work.

Request `params` fields:

- `applicant_name`, `organization`, `role`
- `email`, `login`, `password`, `confirm_password`
- `country_id`, `phone_code`, `phone`
- `province`, `district`, `message`
- `father_name`, `nid_number`, `representative_title`
- `business_license_number`, `institutional_registration_number`
- `current_location`, `website`

Response result on success:

```json
{
  "success": true,
  "verification_required": true,
  "application_status": "pending",
  "message": "Check your email to verify your account."
}
```

For buyer/customer roles, `application_status` is `not_required`. Never
return a password, session cookie, API key, or internal record identifiers.

## Required shared server-side workflow

1. Apply the exact validations already used by `/registry/register`: role
   allowlist, required organization for seller/institution roles, email/login
   syntax, password length/strength/match, field limits, phone digits and
   country/calling-code consistency, honeypot and anti-abuse/rate limiting.
2. Check duplicates across users, registration applications, and partners
   using the existing rules. Return safe field-level validation errors without
   disclosing whether an arbitrary email belongs to an account.
3. Call `request.env["res.users"].sudo().signup(signup_values, token=None)`
   with `na_signup_registry_role`. Let the existing
   `_signup_create_user` override assign buyer roles or create the single
   pending seller/institution application.
4. Update the newly created user's existing partner with the additional
   profile fields. Update the existing application created by
   `_signup_create_user`; do not create a second application.
5. Issue the existing email verification using
   `noor.azar.email.verification.issue_for_user(user)`. Do not mark the
   email verified, approve the partner, approve the seller application, or
   grant tokens.
6. Return a generic success response. Email verification and Registry Manager
   approval remain separate states.

## Native website signup form

Extend the existing `auth_signup.signup` QWeb template with the same
registration fields and hidden role/account-path values. Extend
`_prepare_signup_values` and the native POST handler to validate and persist
the additional fields after the one native signup call. Preserve invitation
token signup behavior. Do not call `do_signup` and `res.users.signup`
twice.

## Security and compatibility requirements

- The mobile endpoint must not use `sudo().create()` for users, partners,
  applications, inquiries, or tokens.
- No unrestricted model access, arbitrary field writes, or public account
  enumeration.
- Apply rate limiting and abuse protection appropriate to public signup.
- Do not auto-login the user after signup; require email verification first.
- Existing user/partner identities, token balances, token ledger, approval
  process, and existing applications must remain unchanged.
- The existing public product endpoint and its country visibility domain are
  out of scope and must not be modified.
- Keep the native `/web/session/authenticate` login. Flutter stores the Odoo
  session cookie in secure storage and validates it using
  `/web/session/get_session_info`.

## Deployment gate

Before any production change: inspect the exact addon files and model field
definitions, make a verified DB + filestore + addon/config backup, install the
candidate files, run Python/XML checks, and obtain explicit approval before
module upgrade or service restart. No production operation is authorized by
this candidate commit.
