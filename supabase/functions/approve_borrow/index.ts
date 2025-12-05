import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    const { borrow_request_id, approved, comments } = await req.json();
    const authHeader = req.headers.get("Authorization");

    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Authorization header required" }),
        { status: 401, headers: { "Content-Type": "application/json" } }
      );
    }

    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      {
        global: {
          headers: { Authorization: authHeader },
        },
      }
    );

    // Get current user
    const {
      data: { user },
      error: userError,
    } = await supabaseClient.auth.getUser();

    if (userError || !user) {
      return new Response(
        JSON.stringify({ error: "Unauthorized" }),
        { status: 401, headers: { "Content-Type": "application/json" } }
      );
    }

    // Get user profile to check role
    const { data: userProfile } = await supabaseClient
      .from("user_profiles")
      .select("role, department_id")
      .eq("id", user.id)
      .single();

    if (!userProfile || (userProfile.role !== "Admin" && userProfile.role !== "Staff")) {
      return new Response(
        JSON.stringify({ error: "Insufficient permissions" }),
        { status: 403, headers: { "Content-Type": "application/json" } }
      );
    }

    // Get borrow request
    const { data: borrowRequest, error: requestError } = await supabaseClient
      .from("borrow_requests")
      .select("*")
      .eq("id", borrow_request_id)
      .single();

    if (requestError || !borrowRequest) {
      return new Response(
        JSON.stringify({ error: "Borrow request not found" }),
        { status: 404, headers: { "Content-Type": "application/json" } }
      );
    }

    // Check if user can approve (same department or admin)
    if (
      userProfile.role !== "Admin" &&
      borrowRequest.department_id !== userProfile.department_id
    ) {
      return new Response(
        JSON.stringify({ error: "Cannot approve requests from other departments" }),
        { status: 403, headers: { "Content-Type": "application/json" } }
      );
    }

    // Update borrow request
    const updateData: any = {
      status: approved ? "Approved" : "Rejected",
      approved_by: user.id,
      approved_at: new Date().toISOString(),
    };

    if (comments) {
      updateData.rejection_reason = comments;
    }

    const { data: updatedRequest, error: updateError } = await supabaseClient
      .from("borrow_requests")
      .update(updateData)
      .eq("id", borrow_request_id)
      .select()
      .single();

    if (updateError) {
      return new Response(
        JSON.stringify({ error: "Failed to update request" }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    // Create notification for requester
    await supabaseClient.from("notifications").insert({
      user_id: borrowRequest.requested_by,
      title: approved ? "Borrow Request Approved" : "Borrow Request Rejected",
      message: approved
        ? `Your borrow request has been approved`
        : `Your borrow request has been rejected: ${comments || "No reason provided"}`,
      type: approved ? "Success" : "Warning",
      category: "Borrow",
      related_entity_type: "BorrowRequest",
      related_entity_id: borrow_request_id,
    });

    return new Response(
      JSON.stringify({ success: true, borrow_request: updatedRequest }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});

