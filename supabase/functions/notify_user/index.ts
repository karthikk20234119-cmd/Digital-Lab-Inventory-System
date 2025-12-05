import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    const {
      user_id,
      title,
      message,
      type,
      category,
      related_entity_type,
      related_entity_id,
      send_email = false,
      send_fcm = true,
    } = await req.json();

    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      {
        auth: {
          autoRefreshToken: false,
          persistSession: false,
        },
      }
    );

    // Create in-app notification
    const { data: notification, error: notifError } = await supabaseClient
      .from("notifications")
      .insert({
        user_id,
        title,
        message,
        type: type || "Info",
        category,
        related_entity_type,
        related_entity_id,
      })
      .select()
      .single();

    if (notifError) {
      return new Response(
        JSON.stringify({ error: "Failed to create notification" }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    // Get user profile for email/FCM (moved outside conditional blocks)
    let userProfile: { email?: string } | null = null;
    if (send_email || send_fcm) {
      const { data: profile } = await supabaseClient
        .from("user_profiles")
        .select("email")
        .eq("id", user_id)
        .single();
      userProfile = profile;
    }

    // Send FCM if enabled
    if (send_fcm && userProfile) {
      // In production, send FCM via Firebase Admin SDK
      // This is a placeholder
    }

    // Send email if enabled
    if (send_email && userProfile?.email) {
      // In production, send email via Supabase or SendGrid
      // This is a placeholder
    }

    return new Response(
      JSON.stringify({ success: true, notification }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});

