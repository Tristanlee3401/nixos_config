# Email with aerc; its accounts and app passwords come from secrets.
{
  make_user_secret,
  pkgs,
  username,
  ...
}:

{
  sops.secrets = {
    aerc_accounts_config = make_user_secret ".config/aerc/accounts.conf" "0600";
    gmail_app_password = make_user_secret ".config/aerc/gmail_password" "0400";
    zoho_app_password = make_user_secret ".config/aerc/zoho_password" "0400";
  };

  users.users.${username}.packages = [ pkgs.aerc ];
}
