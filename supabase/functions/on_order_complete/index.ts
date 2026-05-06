// Supabase Edge Function: Triggered when an order status changes to 'confirmed'
// Sends notification to the seller about the completed payment

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

serve(async (req) => {
  try {
    const { record, old_record } = await req.json();

    // Only proceed if status changed to 'confirmed'
    if (record.status !== "confirmed" || old_record.status === "confirmed") {
      return new Response(JSON.stringify({ message: "No action needed" }), {
        status: 200,
      });
    }

    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // Get the listing and seller details
    const { data: listing } = await supabase
      .from("listings")
      .select("*, users!inner(name, phone, fcm_token)")
      .eq("id", record.listing_id)
      .single();

    if (!listing) {
      return new Response(JSON.stringify({ error: "Listing not found" }), {
        status: 404,
      });
    }

    const sellerName = listing.users.name;
    const sellerPhone = listing.users.phone;
    const sellerFcmToken = listing.users.fcm_token;
    const mpesaReceipt = record.mpesa_receipt;
    const amount = record.amount;
    const cropType = listing.crop_type;

    // Send SMS notification to seller via backend
    const smsMessage = `DigiFarm: Your ${cropType} has been sold for KSh ${amount}. M-PESA receipt: ${mpesaReceipt}. Thank you!`;

    // TODO: Call Africa's Talking SMS API or internal SMS endpoint
    console.log(
      `Notifying seller ${sellerName} (${sellerPhone}): ${smsMessage}`
    );

    // Send push notification if FCM token exists
    if (sellerFcmToken) {
      // TODO: Send FCM push notification
      console.log(`Sending FCM to token: ${sellerFcmToken}`);
    }

    return new Response(
      JSON.stringify({
        message: "Seller notified",
        seller: sellerName,
        amount,
        receipt: mpesaReceipt,
      }),
      { status: 200 }
    );
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
    });
  }
});
