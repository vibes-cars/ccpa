defmodule CcpaAppWeb.EmailProcessorLive do
  use CcpaAppWeb, :live_view

  alias CCPA.CCPA

  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:emails, "")
     |> assign(:processing, false)
     |> assign(:results, [])
     |> assign(:total, 0)
     |> assign(:processed, 0)
     |> assign(:page_title, "CCPA Email Processor"),
     layout: false}
  end

  def render(assigns) do
    ~H"""
    <div class="bg-white antialiased min-h-screen">
      <div class="px-4 py-10 sm:px-6 sm:py-28 lg:px-8 xl:px-28 xl:py-32">
        <div class="mx-auto max-w-3xl">
            <div class="text-center">
              <p class="text-lg text-zinc-600 mb-8">
                Enter a list of emails to process:
              </p>
            </div>

            <div class="bg-zinc-50 rounded-2xl p-8">
              <form phx-submit="process" class="space-y-6">
                <div>
                  <label for="emails" class="block text-sm font-medium leading-6 text-zinc-900 mb-2">
                    Emails (one per line or comma-separated):
                  </label>
                  <textarea
                    name="emails"
                    id="emails"
                    phx-model="emails"
                    rows="6"
                    class="block w-full rounded-md border-0 py-2 px-3 text-zinc-900 shadow-sm ring-1 ring-inset ring-zinc-300 placeholder:text-zinc-400 focus:ring-2 focus:ring-inset focus:ring-orange-500 sm:text-sm sm:leading-6 resize-vertical"
                    placeholder="user1@example.com&#10;user2@example.com&#10;user3@example.com"
                    required
                    disabled={@processing}
                  ><%= @emails %></textarea>
                </div>

                <div class="flex justify-center">
                  <button
                    type="submit"
                    disabled={@processing} -*+
                    class="rounded-md bg-orange-500 px-6 py-2.5 text-sm font-semibold text-white shadow-sm hover:bg-orange-400 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-orange-500 transition-colors disabled:bg-gray-400 disabled:cursor-not-allowed flex items-center gap-2"
                  >
                    <%= if @processing do %>
                      <svg class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                        <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                        <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                      </svg>
                      <span>Processing... (<%= @processed %>/<%= @total %>)</span>
                    <% else %>
                      <span>Process Emails</span>
                    <% end %>
                  </button>
                </div>
              </form>
            </div>

            <%= if length(@results) > 0 do %>
              <div class="mt-8 bg-white rounded-2xl p-8 shadow-sm border border-zinc-200">
                <h3 class="text-lg font-semibold text-zinc-900 mb-4">Processing Results:</h3>
                <div class="space-y-4">
                  <%= for {email, email_results} <- @results do %>
                    <div class="border border-zinc-200 rounded-lg p-4 bg-zinc-50">
                      <h4 class="font-semibold text-zinc-900 mb-3 flex items-center">
                        <svg class="h-5 w-5 mr-2 text-zinc-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 12a4 4 0 10-8 0 4 4 0 008 0zm0 0v1.5a2.5 2.5 0 005 0V12a9 9 0 10-9 9m4.5-1.206a8.959 8.959 0 01-4.5 1.207" />
                        </svg>
                        <%= email %>
                      </h4>
                      <div class="space-y-2 ml-7">
                        <%= for result <- email_results do %>
                          <div class={"px-3 py-2 rounded-md text-sm #{result_class(result)}"}>
                            <div class="flex items-start">
                              <span class="flex-shrink-0 mr-2">
                                <%= if success?(result) do %>
                                  <svg class="h-4 w-4 text-green-600" fill="currentColor" viewBox="0 0 20 20">
                                    <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
                                  </svg>
                                <% else %>
                                  <svg class="h-4 w-4 text-red-600" fill="currentColor" viewBox="0 0 20 20">
                                    <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
                                  </svg>
                                <% end %>
                              </span>
                              <div class="flex-1">
                                <%= format_result_message(result) %>
                              </div>
                            </div>
                          </div>
                        <% end %>
                      </div>
                    </div>
                  <% end %>
                </div>
              </div>
            <% end %>
          </div>
        </div>
      </div>
    """
  end

  def handle_event("process", %{"emails" => emails_text}, socket) do
    # Parse emails
    email_list =
      emails_text
      |> String.split(~r/[,\n]/)
      |> Enum.map(&String.trim/1)
      |> Enum.filter(&(&1 != ""))

    if length(email_list) == 0 do
      {:noreply, socket}
    else
      # Start processing
      socket =
        socket
        |> assign(:processing, true)
        |> assign(:results, [])
        |> assign(:total, length(email_list))
        |> assign(:processed, 0)
        |> assign(:emails, emails_text)

      # Process emails asynchronously
      parent = self()

      Task.start(fn ->
        Enum.each(email_list, fn email ->
          results = CCPA.process_single_email(email)
          send(parent, {:email_processed, email, results})
        end)

        send(parent, :processing_complete)
      end)

      {:noreply, socket}
    end
  end

  def handle_info({:email_processed, email, results}, socket) do
    {:noreply,
     socket
     |> assign(:results, socket.assigns.results ++ [{email, results}])
     |> assign(:processed, socket.assigns.processed + 1)}
  end

  def handle_info(:processing_complete, socket) do
    {:noreply, assign(socket, :processing, false)}
  end

  defp success?(result) do
    case result do
      {:ok, _, _, _, _} -> true
      {:error, _, _, _, _} -> false
      _ -> false
    end
  end

  defp result_class(result) do
    if success?(result) do
      "bg-green-50 border border-green-200"
    else
      "bg-red-50 border border-red-200"
    end
  end

  defp format_result_message(result) do
    case result do
      {:ok, :requests, _email, count, repo_name} ->
        "✓ #{repo_name}: Obfuscated #{count} request(s)"

      {:ok, :leads, _email, count, repo_name} ->
        "✓ #{repo_name}: Obfuscated #{count} lead(s)"

      {:error, :requests, _email, reason, repo_name} ->
        reason_str = case reason do
          %{message: msg} -> msg
          other -> inspect(other)
        end
        "✗ #{repo_name} requests: #{reason_str}"

      {:error, :leads, _email, reason, repo_name} ->
        reason_str = case reason do
          %{message: msg} -> msg
          other -> inspect(other)
        end
        "✗ #{repo_name} leads: #{reason_str}"

      _ ->
        "Unknown result"
    end
  end
end
