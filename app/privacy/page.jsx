import Link from "next/link";
import { FEATURES, SITE, adsLive } from "../../lib/config";

// Play Store requires every app to link a privacy policy URL — this page is
// what you paste into Play Console. Keep it TRUTHFUL: if you ever add
// analytics, ads, accounts or a contact form, update this page AND the Play
// Console Data safety form together, in the same change.
//
// Everything below was checked against the code on 3 Sep 2026: no analytics
// SDK, no ad SDK, no cookies, no account system. The one third party a
// visitor's browser actually contacts is Google Fonts.
//
// SIGN-IN SHIPPED ON 23 OCT 2026, and this page changed in the same commit —
// which is the whole point of the rule above. Google sign-in is OPTIONAL and
// gates nothing: every IPO page is public and stays public. But an account
// now exists, Firebase holds a name, email and avatar for whoever makes one,
// and a reader's browser now talks to Google's identity servers. All three
// are disclosed below. If sign-in is ever removed, this section goes with it.
//
// PAN STORAGE REVERSED THE SITE'S OLDEST PROMISE, on the owner's explicit
// instruction. Until now this page said a PAN never reached our server and
// that was true: it lived in the reader's own browser, and the KFin lookup
// was built browser-direct precisely so it stayed there. PANs now live in
// Firestore under the signed-in reader's uid. That makes this project a data
// fiduciary for a government identifier under the DPDP Act — so the section
// below states exactly what is held, where, who can reach it, and how to
// have it deleted. Phone sign-in shipped at the same time, which means a
// phone number is also held for anyone who uses it. If PAN storage is ever
// withdrawn, this section and the Play Console Data safety form go with it.
//
// THE ALLOTMENT PAGE ASKS FOR A PAN. That is personal data under the DPDP
// Act, and this page once said there was nowhere on the site to enter one —
// written before that page existed and left standing after it shipped, which
// made this document untrue for four days.
//
// The sentence that replaced it — "the PAN never reaches OUR server" — was
// true until 23 Oct 2026 and is not any more. PANs are stored in Firestore
// under the signed-in reader's uid. The KFin lookup is still browser-direct,
// so that specific claim survives for the LOOKUP; it no longer survives for
// storage. Both are stated separately below, because conflating them is how
// this page went wrong the first time.

// Static content, but not for a year.
//
// Next marks a prerendered page `s-maxage=31536000` on the assumption that a
// deploy purges the CDN. Hostinger's does not, so an edit to this page was
// invisible behind an edge copy until the cache felt like expiring — measured
// at an hour and a half old and counting, still serving text two commits out
// of date. Ten minutes is long enough that this costs nothing and short
// enough that a correction actually reaches a reader.
export const revalidate = 600;

export const metadata = {
  title: "Privacy Policy",
  description: `Privacy policy for ${SITE.name} — what data the website and Android app do and do not collect.`,
  alternates: { canonical: "/privacy" },
  robots: { index: true, follow: true },
};

const EFFECTIVE_DATE = "1 January 2027";

// A name dropped from saved KFin answers on this day; it is not the date above.
const KFIN_NAME_DATE = "27 December 2026";

// REWRITTEN 23 DEC 2026 after an audit compared every claim here with the
// code. Seven were wrong: the KFin answer IS saved to the account (with the
// application number); allotment notes are in the database, not the browser;
// the typeface is self-hosted, not fetched from Google; phone sign-in is
// switched off; the browser does contact Supabase (news photos) and Google
// (profile picture); the nightly check sends a PAN in a web address to one
// registrar, as that registrar's own page does; and one kind of published
// figure had been withdrawn. Each is corrected below and the change is recorded in
// "Changes to this policy" rather than silently patched.

// Ads are disclosed here BEFORE they serve, which is both Google's
// requirement and the only way this page stays true across the switch.
// The tense changes with the flag; the substance does not.

export default function PrivacyPage() {
  const host = SITE.url.replace("https://", "");
  const ads = adsLive();
  return (
    <div className="container page-pad">
      <article className="card page-card">
        <h1>Privacy Policy</h1>
        <p className="subtitle">
          {SITE.name} ({host}) · Effective {EFFECTIVE_DATE}
        </p>

        <h2>The short version</h2>
        <p>
          You can read every page on this site without telling us anything.
          There is no contact form and no analytics
          {ads
            ? ". This site carries advertising from Google, which is loaded only if you allow it and never on a page where you sign in or enter a PAN."
            : ", and no advertising runs on this site today."}{" "}
          The Android app, from version 1.5.0, can show ads from Google that
          are not based on what you have read or done;{" "}
          <a href="#app-advertising">what that involves</a> is set out below.{" "}
          Nothing you read here is recorded against you by us.
        </p>
        <p>
          There is <strong>one optional account</strong>, signed in with
          Google. Every IPO page is public with or without it.{" "}
          {FEATURES.myPanTab
            ? "What the account adds is the allotment check: that needs your PAN, and a PAN is only ever stored against an account."
            : "Its one use was checking allotment from a saved PAN, which is switched off at present; a PAN saved earlier is still held against the account until you remove it."}{" "}
          Browse without signing in and we never learn who you are.
        </p>

        <h2>What we do not collect</h2>
        <p>
          No demat or bank details, no phone number, and no financial
          information of any kind. We never ask for them and there is nowhere
          on the site to enter them. A PAN only if you choose to save one —
          the sections below say exactly what happens to it. The search box on
          the dashboard filters the list inside your own browser — what you
          type is never sent anywhere.
        </p>
        <p>
          Your name, email address and profile picture are collected{" "}
          <strong>only if you choose to sign in</strong>. Browse without
          signing in and none of it exists.
        </p>

        <h2>If you sign in</h2>
        <p>
          Sign-in is entirely optional. Nothing on this site is hidden behind
          it: the dashboard, every IPO page, the news and the documents are
          public and stay public whether you sign in or not. The account page
          is the only page that requires one, and the only thing on it is you.
        </p>
        <p>
          Sign-in is with <strong>Google</strong>, and there is{" "}
          <strong>no password</strong> — we never see one. Google tells us
          your name, your email address and your profile picture, and we keep
          those three.{" "}
          {FEATURES.phoneSignIn
            ? "You can also sign in with a phone number: Google texts a six-digit code and we keep the number."
            : "Sign-in by phone number is not offered, so no phone number is held."}
        </p>
        <p>
          They are held by <strong>Google Firebase Authentication</strong>, in
          a project controlled by {SITE.owner}, under{" "}
          <a
            href="https://firebase.google.com/support/privacy"
            target="_blank"
            rel="noopener noreferrer nofollow"
          >
            Google&apos;s privacy terms for Firebase
          </a>
          . We do not copy them into our own database, we do not build a
          profile from them, and we do not use them to track what you read —
          the pages you visit are not linked to your account anywhere.
        </p>
        <p>
          <strong>Deleting it.</strong> Sign out any time from your account
          page; that ends the session on your device. To remove the account
          and everything Firebase holds for it, use{" "}
          <strong>Delete account</strong> at the bottom of your account page,
          or <Link href="/contact">ask us</Link> (see{" "}
          <Link href="/delete-account">how to delete your account</Link>). You can
          also revoke this site&apos;s access from your{" "}
          <a
            href="https://myaccount.google.com/permissions"
            target="_blank"
            rel="noopener noreferrer nofollow"
          >
            Google account permissions
          </a>
          .
        </p>

        <h2>Your PAN, and the KFin check</h2>
        {!FEATURES.myPanTab && (
          <p className="note-box" role="note">
            <strong>Saved-PAN checking is switched off at present.</strong>{" "}
            The allotment page currently asks for no PAN: it names each
            issue&apos;s registrar and the steps to check on the
            registrar&apos;s own site. No new PAN can be saved and the KFin
            check described below is not offered. What follows describes how
            a PAN saved <em>earlier</em> is held, because it stays on your
            account until you remove it — which you can do, one PAN at a
            time, under <strong>Your PANs</strong> on your{" "}
            <Link href="/account">account page</Link>. The nightly check is
            paused as well: since 23 December 2026 our server sends no saved
            PAN to any registrar, including PANs it had been switched on for.
          </p>
        )}
        <p>
          The <Link href="/allotment">allotment page</Link> has a box for PAN
          numbers, so that it can check your allotment for you where the
          registrar allows it, and hand you the right registrar with your PAN
          ready where it does not. Along with the sign-in box, that is the
          only place on this site that asks for anything personal, and it is
          the one worth being most precise about.
        </p>
        <p>
          <strong>Saving one needs an account, and the next section is the one
          to read for that.</strong> A PAN you save is held in our database
          against your account. It is not kept in your browser, and it is
          never put in an address on this site, which would have placed it in
          your browser history and in server logs.
        </p>
        <p>
          <strong>The KFin request itself does not come to us.</strong> For
          issues whose registrar is KFin Technologies, pressing Check sends
          the PAN from your browser directly to KFin&apos;s own allotment
          server — the same request their page makes when you use it there —
          and the answer comes back the same way. KFin receives it under{" "}
          <a
            href="https://www.kfintech.com/privacy-policy/"
            target="_blank"
            rel="noopener noreferrer nofollow"
          >
            their privacy policy
          </a>
          . Our server is not on the path of that request.
        </p>
        <p>
          <strong>The answer is then saved to your account, and that does
          reach us.</strong> So that you do not have to ask again, your browser
          stores what KFin answered in our database under your account:
          whether shares were allotted, how many were applied for and
          allotted, the category, and the application number. The applicant
          name KFin returns is shown to you on the page but, from{" "}
          {KFIN_NAME_DATE}, is no longer saved; an answer saved before that
          date may still include it until you check again or erase it. An
          earlier version of this page said the site could not see the
          answer. That was wrong, and is corrected here.
        </p>
        <p>
          Every other registrar answers only on its own page — behind a
          CAPTCHA, or a server that refuses requests from other sites — so
          opening their page and reading it stays with you. If you record what
          you found there, that note is saved to your account in the same way.
        </p>

        <h2>Your PAN, if you save one</h2>
        <p>
          <strong>This changed on 23 October 2026, and in your favour only
          partly — so it is worth reading.</strong> Until that date a PAN you
          typed here never left your browser, and this page said so. It now
          leaves: a PAN you save is stored in Google Firestore, in a document
          under your own account id, in Google&apos;s Mumbai region.
        </p>
        <p>
          We made that change so your PAN follows you between your phone and
          your computer instead of being stranded on one device. The cost is
          that {SITE.owner} now holds a government identifier, and under
          India&apos;s DPDP Act that carries real duties. Here is the whole of
          what we do:
        </p>
        <ul className="policy-list">
          <li>
            <strong>Only yours.</strong> Security rules on the database allow
            a signed-in reader to read and write documents under their own
            account id and nothing else. Not other readers&apos; — and that is
            enforced by the database, not by our code being careful.
          </li>
          <li>
            <strong>Only if you are signed in.</strong> There is no path that
            stores a PAN for a signed-out visitor — not in the database, not
            in your browser&apos;s storage, not anywhere. Sign out and
            anything PAN-shaped on the device is erased.
          </li>
          <li>
            <strong>Deleted means deleted.</strong> Remove a PAN and the
            document is deleted. There is no archive, no tombstone and no
            backup copy we keep — the project is on Firebase&apos;s free tier,
            which has no scheduled backups at all.
          </li>
          <li>
            <strong>Not used for anything else.</strong> We do not look at it,
            do not analyse it and do not link it to what you read. A KFin
            check you press still goes from your own browser straight to KFin.
            The one time our server sends a PAN anywhere is the nightly check
            below, and only for a PAN you switched it on for.
          </li>
        </ul>

        <h2>The nightly check, if you switch it on</h2>
        {!FEATURES.myPanTab && (
          <p>
            <strong>Paused.</strong> The nightly check has not run since 23
            December 2026 and does not run while saved-PAN checking is
            switched off: no PAN is read for it and no registrar is
            contacted. The rest of this section describes how it worked, and
            how it will work if it is switched back on — which would be
            announced here first. Answers it saved earlier stay on your
            account until you remove the PAN.
          </p>
        )}
        <p>
          Each saved PAN has its own <strong>Check every night</strong> switch,
          off unless you turn it on when you add the PAN. If it is a family
          member&apos;s PAN, switch it on only if they have agreed.
          {FEATURES.myPanTab
            ? " It can be changed later under “Manage saved PANs” on the allotment page."
            : " While saved-PAN checking is switched off the switch is not shown and the check does not run for any PAN."}
        </p>
        <ul className="policy-list">
          <li>
            <strong>What happens.</strong> Between 1 and 5 AM IST, for IPOs
            whose allotment came out in the past week, our server sends the PAN
            to that IPO&apos;s registrar&apos;s public allotment lookup — today
            Bigshare Services, Maashitla Securities, MAS Services and Purva
            Sharegistry — the same lookup you
            would use on their site, under their privacy policies. One of
            them, Maashitla, takes the PAN as part of the lookup address, as
            its own page does; that address goes from our server to theirs
            over an encrypted connection and is not written to any log of
            ours.
          </li>
          <li>
            <strong>Limits.</strong> At most ten PANs per account are
            checked, and our own job logs record how many lookups ran, never
            a PAN or its result.
          </li>
          <li>
            <strong>What is kept.</strong> The answer — allotted, not allotted
            or no application found — with the share counts and application
            number, saved under your account so the allotment page shows it.
            The applicant name the registrar returns is not kept. A PAN that
            already has a final answer for an IPO is not sent again for it.
          </li>
          <li>
            <strong>Switching it off</strong> stops it from the next night.
            Removing the PAN removes it and every saved answer for it.
          </li>
        </ul>
        <p>
          You can remove any PAN with the <strong>Remove</strong> link beside
          it on your <Link href="/account">account page</Link>, or delete the
          whole account and everything under it from the same page (
          <Link href="/delete-account">how</Link>).
        </p>

        <h2>If you turn on notifications</h2>
        <p>
          IPO alerts are sent only by the <strong>IPO Investor mobile app</strong>,
          never by this website. They are{" "}
          <strong>off unless you turn them on</strong> in the app, and your
          phone asks your permission first. They work with or without an
          account.
        </p>
        <p>
          When you turn them on, we store a <strong>push token</strong> — a
          random address your phone&apos;s push service issues so an alert can
          reach it — together with which alerts you chose, a random device id
          the app made up, the language, and, if you are signed in, your
          account id. That record is in Google Firebase (Firestore), like the
          account itself.
        </p>
        <p>
          Alerts are sent through Google&apos;s Firebase Cloud Messaging (and
          Apple&apos;s push service on iPhone). Each alert carries the same text
          everyone subscribed to it receives — an IPO&apos;s name, dates or
          listing price — and never your PAN, your name or anything else about
          you. We log, per device, which alerts were delivered, so the same
          alert is never sent twice; that log holds the device id and account
          id, not your token or any personal detail.
        </p>
        <p>
          Turn alerts off at any time in the app&apos;s notification settings
          or in your phone&apos;s settings. A token that stops working is
          deleted automatically the next time an alert is sent.
        </p>

        <h2>What is stored in your browser</h2>
        <p>
          The following sit in local storage on your own device, none of them
          cookies set by us. Your PAN, your allotment answers and your notes
          are <strong>not</strong> among them — they are in the database, as
          the sections above say:
        </p>
        <ul className="policy-list">
          <li>
            <code>theme</code> — whether you chose light or dark.
          </li>
          <li>
            <code>firebase:authUser:…</code> — written by Google&apos;s sign-in
            library, and only if you sign in. It is what keeps you signed in
            between visits. Signing out removes it.
          </li>
          {ads && (
            <li>
              <code>ipo-ads-consent</code> — whether you allowed or declined
              advertising, and when. It is asked again after six months.
            </li>
          )}
        </ul>
        <p>
          Older versions of this site kept allotment answers and notes in
          browser storage. They have been moved to your account, and anything
          PAN-shaped left on a device is erased when you sign out or open the
          site signed out.
        </p>
        <p>
          Clearing your browser data for this site removes all of the above.
          What is held in your account is removed from your{" "}
          <Link href="/account">account page</Link>. A service worker keeps a
          copy of the site&apos;s own scripts, styles, icons and an offline
          notice so pages open quickly; it stores no IPO data and nothing
          about you.
        </p>
        <p>
          {ads ? (
            <>
              We set no analytics or tracking cookies of our own. Advertising
              cookies are a separate matter and are set by Google, not by us,
              and only if you allow advertising — the section below says what
              they do and how to refuse them.
            </>
          ) : (
            <>
              We set <strong>no</strong> advertising, tracking or analytics
              cookies today. There are none to reject, which is why you are
              not asked. Advertising is planned, and the section below
              describes what will change when it arrives.
            </>
          )}
        </p>

        <h2 id="app-advertising">Ads in the Android app</h2>
        <p>
          Version 1.5.0 and later of the IPO Investor app can show ads from{" "}
          <strong>Google AdMob</strong>: banners, short videos that start
          muted, and now and then a full-screen ad when you go back from an
          IPO&apos;s page. Each is marked as an ad. Earlier versions show
          none. This section is about the app only; the website is covered in
          the next one.
        </p>
        <ul className="policy-list">
          <li>
            <strong>Not personalised.</strong> Every ad we ask for is
            non-personalised, for every reader in every country: it is not
            chosen from your past behaviour. Google may choose it by what the
            app is about and by your rough location, such as your city.
          </li>
          <li>
            <strong>No advertising ID.</strong> The app does not ask Android
            for permission to read your phone&apos;s advertising ID, so
            Google&apos;s ad software does not get it from this app.
          </li>
          <li>
            <strong>What Google&apos;s ad software collects.</strong> Your IP
            address, from which a rough location can be estimated; how you use
            the app and its ads, such as opening it, tapping an ad or watching
            a video; technical details such as crashes, start-up time and
            performance; and identifiers for the app or device, such as
            Android&apos;s app set ID. Google says it uses these for
            advertising, analytics and preventing fraud, and that they are
            encrypted on the way to it. It may also use identifiers to limit
            how often you see the same ad.
          </li>
          <li>
            <strong>What we pass on.</strong> Nothing about you: not your
            alerts, your searches or the IPOs you opened. We receive totals
            of ads shown, taps and earnings, with nobody attached.
          </li>
          <li>
            <strong>Where it runs.</strong> The ad software starts only when
            an ad is about to be shown. We can switch ads off for everyone at
            any time, and while they are off it is not started.
          </li>
        </ul>
        <p>
          <strong>In the European Economic Area, the UK and Switzerland</strong>{" "}
          you are asked first. A form from Google appears before the first ad
          is requested, names the companies involved, and lets you consent,
          refuse or choose in detail. Your answer is kept on your phone, and
          you can change it at any time in the app under{" "}
          <strong>Settings → Advertising choices</strong>. Refusing takes
          nothing away from the app.
        </p>
        <p>
          Google handles this data under{" "}
          <a
            href="https://policies.google.com/privacy"
            target="_blank"
            rel="noopener noreferrer"
          >
            its privacy policy
          </a>
          , and explains{" "}
          <a
            href="https://policies.google.com/technologies/partner-sites"
            target="_blank"
            rel="noopener noreferrer"
          >
            how it uses information from apps that use its services
          </a>
          . No ad appears in an alert, or on a screen that has failed to load.
        </p>

        <h2>Advertising on this website</h2>
        <p id="advertising">
          {ads
            ? "This site carries advertising served by Google AdSense."
            : "This site will carry advertising served by Google AdSense. Nothing described in this section is happening yet — it is set out in advance because a policy that only mentions ads after they appear is a policy nobody read in time."}
        </p>
        <p>
          <strong>You are asked first.</strong> No advertising script is
          loaded until you choose <em>Allow ads</em> in the notice shown on
          your first visit. If you choose <em>Decline</em>, none is loaded at
          all. You can change your answer at any time with the{" "}
          <em>Advertising choices</em> link at the foot of every page, and the
          question is asked again after six months.
        </p>
        <p>
          If you allow them: third-party vendors, including Google, use
          cookies to serve ads based on your prior visits to this website or
          other websites. Google&apos;s use of advertising cookies enables it
          and its partners to serve ads to you based on your visits to this
          site and other sites on the Internet. That processing is
          Google&apos;s, under{" "}
          <a
            href="https://policies.google.com/technologies/partner-sites"
            target="_blank"
            rel="noopener noreferrer"
          >
            its policy for sites that use its services
          </a>
          , and not something we can see: we receive no personal data from it
          and cannot identify anyone from it. What reaches us is a count of
          impressions and earnings, with nobody attached.
        </p>
        <p>
          You may opt out of personalised advertising by visiting{" "}
          <a
            href="https://www.google.com/settings/ads"
            target="_blank"
            rel="noopener noreferrer"
          >
            Google Ads Settings
          </a>
          , or opt out of a third-party vendor&apos;s use of cookies for
          personalised advertising at{" "}
          <a href="https://www.aboutads.info/choices/" target="_blank" rel="noopener noreferrer">
            www.aboutads.info
          </a>
          . You can also block third-party cookies in your browser.
        </p>
        <p>
          Readers in the EEA, the UK and Switzerland are additionally asked
          for consent through a consent tool certified by Google, before any
          advertising cookie is set, and can change that answer at any time.
        </p>
        <p>
          <strong>Pages that never carry an ad or an advertising script.</strong>{" "}
          The <Link href="/allotment">allotment page</Link>, your account page,
          the sign-in page, the delete-account page and the admin pages —
          anywhere a PAN, an identity or an account is entered or shown — and
          the offer documents served through this site, which are handed over
          exactly as the exchange published them. The policy pages (this one,
          the terms, contact, editorial standards, about and FAQ) and error
          pages carry none either. This is enforced in the site&apos;s code
          rather than left to care: advertising can load only on the
          dashboard, the IPO pages and the news pages, and if you move from
          one of those to a page on the list above the page is reloaded
          without it. No PAN, account detail or other personal data is ever
          passed to an advertiser or placed in an advertising request.
        </p>

        <h2>Third parties your browser contacts</h2>
        <p>
          <strong>Our database provider, Supabase,</strong> for the photos on
          news articles, which your browser loads directly from its storage.
          In the Android app the IPO data itself is also read directly from
          Supabase. Those requests carry your IP address and browser or
          device details, as any request does, and nothing that identifies
          you to us.
        </p>
        <p>
          <strong>Google,</strong> in four cases only: if you sign in
          (Firebase Authentication, and your profile picture, which is loaded
          from Google&apos;s servers); if you save a PAN or turn on
          notifications in the app (Firebase); if the app fails (Crashlytics,
          see Error reports); and for ads: on this site only if you allow
          them, and in the app as described under Ads in the Android app. The sections above say what each sends.
        </p>
        <p>
          <strong>KFin Technologies,</strong> only when you press Check for an
          issue it is the registrar of, as described above.
        </p>
        <p>
          The typeface is served from this site, not from Google Fonts. On
          the website the IPO data is fetched by our server, not by your
          browser, so the exchange and our other data sources never see you
          or your device.
        </p>

        <h2>Server logs</h2>
        <p>
          The site is hosted on Hostinger and its database is Supabase. Like
          almost every host, they keep standard technical logs — IP address,
          browser type, which page was requested, when — for security and abuse
          prevention. Those logs are held by those providers under their own
          policies. We do not read them to identify or profile visitors, and we
          do not combine them with anything else.
        </p>

        <h2>Error reports</h2>
        <p>
          When a page or the app breaks, a short report is sent to our Firebase
          project so we can fix it: the error message, the technical trace,
          the page or screen it happened on, the app version, and your browser
          or phone type. It does <strong>not</strong> include your name,
          account, IP address or anything you typed, and before it is sent any
          PAN, email address, phone number, account id or access token in it
          is replaced with a placeholder. Only site admins can read these
          reports. The website&apos;s reports have no automatic expiry: an
          admin deletes them by hand once the fault is fixed.
        </p>
        <p>
          The Android app, in versions after 1.4.0, sends its reports through{" "}
          <strong>Firebase Crashlytics</strong>, a Google service. Besides the
          details above, Crashlytics records the phone&apos;s state at the
          time (such as Android version and free memory) and a random id for
          that installation of the app, which counts how many phones a fault
          affects and is not linked to your name or account. If the app itself
          is brought down by Android, the technical trace is sent as it is.
          Google keeps these reports for 90 days.
        </p>

        <h2>The data we publish is not about you</h2>
        <p>
          Everything on this site is public market information about companies:
          issue dates, price bands, lot sizes, subscription figures, allotment
          and listing dates, registrar names and listing prices. It is
          collected from the National Stock Exchange of India; issues offered
          only on BSE&apos;s SME platform, and timetable dates, are taken from
          a public IPO listing and are labelled as such. None of it describes
          a visitor.
        </p>
        <p>
          News articles are drafted by an AI model from the facts of a
          published news report and from exchange data, checked automatically
          before publication, and labelled as AI-assisted on the article. See
          our <Link href="/editorial">editorial standards</Link>.
        </p>

        <h2>The Android app</h2>
        <p>
          The Android app shows the same IPO data as this website. The only
          device permission it asks for is <strong>notifications</strong>, and
          only when you turn IPO alerts on — no contacts, no location, no
          storage. It collects nothing beyond what is described above, and
          from version 1.5.0 it can show{" "}
          <a href="#app-advertising">ads from Google</a>.
        </p>

        <h2>Children</h2>
        <p>
          This is a financial market information service and is not directed
          at children under 13, and we do not knowingly let one hold an
          account. Signing in and saving a PAN are both optional and both for
          the person applying for shares, which a child under 13 cannot do. If
          you believe a child has signed in here,{" "}
          <Link href="/contact">tell us</Link> and the account and everything
          under it will be deleted.
        </p>

        <h2>Your rights, and the DPDP Act</h2>
        <p>
          India&apos;s Digital Personal Data Protection Act, 2023 places its
          duties on whoever determines how personal data is processed and
          actually holds it. For a PAN you save to your account, that is{" "}
          <strong>us</strong> — so the rights of access, correction, erasure
          and grievance redressal apply against {SITE.owner}, and the way to
          exercise them is the <Link href="/contact">contact page</Link> or
          the delete controls on the allotment page itself. Where your browser
          sends a PAN to KFin at your request, KFin is the fiduciary for that
          request, as it is when you use their own site.
        </p>
        <p>
          Advertising is the one thing that does not run through us at all.
          Whatever Google sets and reads for ads, on this site or in the app,
          is held by Google, and the rights over it are exercised with them —
          the links in the two advertising sections above are where that is
          done.
        </p>
        <p>
          Until 23 October 2026 this page said we would become a Data Fiduciary
          only if we ever started receiving PANs, and that we were not doing
          that. We now hold a PAN for anyone who saves one, so {SITE.owner}{" "}
          <strong>is</strong> a Data Fiduciary for it, with the duties of
          notice, consent, purpose limitation, retention limits and breach
          reporting that the Act attaches. The test is holding the data and
          deciding its purpose. We also query a registrar ourselves in one
          case only: the nightly check, for a PAN you switched it on for
          {FEATURES.myPanTab ? "." : " — which is paused at present, so today we query no registrar at all."}
        </p>

        <h2>Changes to this policy</h2>
        <p>
          If we ever begin collecting anything we do not collect today —
          analytics, alerts that need an email address, or anything at all
          from a reader who has not signed in — this page will be updated
          with a new effective date <em>before</em> that change goes live, not
          after. That promise was broken once: the
          allotment page shipped on 2 September 2026 with a PAN box while this
          policy still said there was nowhere on the site to enter one. It was
          corrected the next day, and the correction is recorded here rather
          than quietly patched. It was broken a second time on 23 October
          2026: PAN storage went live while several paragraphs here still
          promised a PAN never left your browser. The effective date above is
          the day that was corrected, and the paragraphs that said otherwise
          were rewritten rather than quietly deleted. And a third time, found
          by an audit on 23 December 2026: this page said the site could not
          see a KFin answer when it was in fact saving it to the account, said
          allotment notes stayed in the browser when they are in the
          database, said the typeface came from Google Fonts when it does
          not, and described phone sign-in that is switched off. All of that is corrected
          above, and the applicant name from a KFin answer is no longer saved.
        </p>
        <p>
          On 1 January 2027 the section on ads in the Android app was added,
          before the first version that can show them was released.
        </p>

        <h2>Contact</h2>
        <p>
          Questions about this policy, or a request about anything we hold —
          your account, a saved PAN, or data on your own device — go to our{" "}
          <Link href="/contact">contact page</Link>.
        </p>

        <p className="back-row">
          <Link href="/">← Back to all IPOs</Link> ·{" "}
          <Link href="/terms">Terms of Use</Link>
        </p>
      </article>
    </div>
  );
}
