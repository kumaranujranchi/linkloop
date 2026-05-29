import { action } from "./_generated/server";
import { v } from "convex/values";
import { api } from "./_generated/api";

// Helper function to query DNS records via Google/Cloudflare DNS-over-HTTPS (DoH) API
async function verifyDns(domain: string, expectedToken: string): Promise<boolean> {
  try {
    const url = `https://cloudflare-dns.com/dns-query?name=${encodeURIComponent(domain)}&type=TXT`;
    const res = await fetch(url, { headers: { accept: "application/dns-json" } });
    if (!res.ok) return false;
    const json = await res.json();
    if (!json.Answer) return false;
    
    for (const record of json.Answer) {
      // Remove enclosing quotes in DNS text data
      const txtData = record.data.replace(/"/g, "");
      if (txtData.includes(expectedToken)) {
        return true;
      }
    }
    return false;
  } catch (_) {
    return false;
  }
}

// Helper function to fetch target homepage and parse meta tags
async function verifyMeta(domain: string, expectedToken: string): Promise<boolean> {
  try {
    const res = await fetch(`https://${domain}`, {
      headers: { "User-Agent": "LinkLoopBot/1.0" },
    });
    if (!res.ok) return false;
    const html = await res.text();
    
    // Regex matching: <meta name="linkloop-verification" content="TOKEN" />
    const regex = new RegExp(`<meta\\s+[^>]*name=["']linkloop-verification["'][^>]*content=["']${expectedToken}["']`, "i");
    const regexAlt = new RegExp(`<meta\\s+[^>]*content=["']${expectedToken}["'][^>]*name=["']linkloop-verification["']`, "i");
    return regex.test(html) || regexAlt.test(html);
  } catch (_) {
    return false;
  }
}

// Helper function to fetch standard verification HTML file
async function verifyHtmlFile(domain: string, expectedToken: string): Promise<boolean> {
  try {
    const res = await fetch(`https://${domain}/linkloop-verification.html`, {
      headers: { "User-Agent": "LinkLoopBot/1.0" },
    });
    if (!res.ok) return false;
    const text = await res.text();
    return text.trim().includes(expectedToken);
  } catch (_) {
    return false;
  }
}

export const verifyDomainAction = action({
  args: { id: v.id("websites") },
  handler: async (ctx, args) => {
    // 1. Fetch website property
    const site = await ctx.runQuery(api.websites.getById, { id: args.id });
    if (!site) {
      return { success: false, error: "Property not found" };
    }

    let verified = false;

    // 2. Perform the checks based on verification method
    if (site.verificationType === "dns") {
      verified = await verifyDns(site.url, site.verificationToken);
    } else if (site.verificationType === "meta") {
      verified = await verifyMeta(site.url, site.verificationToken);
    } else if (site.verificationType === "html") {
      verified = await verifyHtmlFile(site.url, site.verificationToken);
    }

    // 3. Update database if verification succeeds
    if (verified) {
      await ctx.runMutation(api.websites.markAsVerified, { id: args.id });
      return { success: true };
    } else {
      return { success: false, error: "Verification token not found on target site. Check your deployment." };
    }
  },
});
