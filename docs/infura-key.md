# Get a free Infura API key

Poolser for Mac, iPhone and iPad reads your positions from the chain through your own Infura key. Infura has a free plan, and one key covers every network you use in Poolser.

Only want to look around first? Open the [web app](https://app.poolser.app) and choose **Use demo data**. It needs no key.

## Create the key

1. Sign up at [app.infura.io/register](https://app.infura.io/register).
2. Open the verification email from Infura and click the link in it.
3. In the Infura dashboard, open **My First Key**. Infura creates this key for you. The free plan includes one key.
4. In the **All Endpoints** tab, check that the networks you use are enabled.
5. Copy the API key. Copy only the key, not the whole `https://` address.

In the key's **Settings** tab, leave **Require API Key secret for all requests** off. Poolser sends only the API key, not the secret.

## Add it to Poolser

### Mac

1. Open Poolser from the menu bar and click the gear icon.
2. Paste the key under **Infura API Key**.
3. Add your public wallet address under **Wallets**, if you have not done it yet.
4. Click **Save & Refresh**.

### iPhone and iPad

1. Open Poolser. The first launch shows the setup form. Later, tap the gear icon.
2. Add your public wallet address under **Wallets**.
3. Paste the key in **Infura API key**.
4. Tap **Save**.

Poolser stores the key in the Keychain on that device. It never needs a private key or a recovery phrase.

## If something does not work

- **No positions on any network:** copy the key again and check that it has no extra characters and is not a full address.
- **One network turned itself off:** your Infura key has no access to it. Enable the network in the Infura dashboard, then turn it on again in Poolser settings.
- **`HTTP 429` in the logs:** too many requests in a short time. Poolser slows down and tries again. A longer refresh interval on Mac also helps.
- **`HTTP 402` in the logs:** the key has used its daily credits. Infura resets them at 00:00 UTC.

Infura lists the current limits on its [pricing page](https://www.infura.io/pricing). Poolser is not affiliated with Infura.
