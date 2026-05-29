import { action } from "./_generated/server";
import { v } from "convex/values";
import { api } from "./_generated/api";

// Helper function to scan a page for an indexable anchor link pointing to a domain
async function checkBacklink(fromUrl: string, toDomain: string): Promise<{ found: boolean; dofollow: boolean }> {
  try {
    const url = fromUrl.startsWith("http") ? fromUrl : `https://${fromUrl}`;
    const res = await fetch(url, {
      headers: { "User-Agent": "LinkLoopBot/1.0" },
    });
    if (!res.ok) return { found: false, dofollow: false };
    const html = await res.text();
    
    // Scan HTML body for <a> tags
    const aTagRegex = /<a\s+([^>]+)>(.*?)<\/a>/gi;
    let match;
    while ((match = aTagRegex.exec(html)) !== null) {
      const attributes = match[1];
      
      // Extract href attribute
      const hrefMatch = /href=["']([^"']+)["']/i.exec(attributes);
      if (hrefMatch) {
        const href = hrefMatch[1];
        if (href.includes(toDomain)) {
          // Check if nofollow exists
          const relMatch = /rel=["']([^"']+)["']/i.exec(attributes);
          const isNofollow = relMatch && relMatch[1].toLowerCase().includes("nofollow");
          return { found: true, dofollow: !isNofollow };
        }
      }
    }
    return { found: false, dofollow: false };
  } catch (_) {
    return { found: false, dofollow: false };
  }
}

export const verifyLinkPlacementAction = action({
  args: { id: v.id("exchange_requests") },
  handler: async (ctx, args) => {
    // 1. Fetch exchange request details
    const details = await ctx.runQuery(api.exchanges.getDetails, { id: args.id });
    if (!details || !details.senderSite || !details.receiverSite) {
      return { success: false, error: "Exchange details not found" };
    }

    const senderSite = details.senderSite;
    const receiverSite = details.receiverSite;

    // 2. Scan both sites to verify reciprocity
    // Sender site must link to receiver site
    const senderCheck = await checkBacklink(senderSite.url, receiverSite.url);
    if (!senderCheck.found) {
      return { success: false, error: `Backlink not found on ${senderSite.url} pointing to ${receiverSite.url}` };
    }
    if (!senderCheck.dofollow) {
      return { success: false, error: `Link on ${senderSite.url} has a nofollow attribute. Only dofollow links count.` };
    }

    // Receiver site must link to sender site
    const receiverCheck = await checkBacklink(receiverSite.url, senderSite.url);
    if (!receiverCheck.found) {
      return { success: false, error: `Reciprocal backlink not found on ${receiverSite.url} pointing to ${senderSite.url}` };
    }
    if (!receiverCheck.dofollow) {
      return { success: false, error: `Link on ${receiverSite.url} has a nofollow attribute. Only dofollow links count.` };
    }

    // 3. Update exchange status in DB and award reputation
    await ctx.runMutation(api.exchanges.updateStatus, {
      id: args.id,
      status: "verified",
    });

    return { success: true };
  },
});
