document.addEventListener("turbo:load", () => {
  const cards = document.querySelectorAll(".pipeline-card");
  const columns = document.querySelectorAll(".pipeline-column");

  if (!cards.length || !columns.length) return;

  cards.forEach((card) => {
    card.addEventListener("dragstart", () => {
      card.classList.add("dragging");
    });

    card.addEventListener("dragend", () => {
      card.classList.remove("dragging");
    });
  });

  columns.forEach((column) => {
    column.addEventListener("dragover", (event) => {
      event.preventDefault();
      column.classList.add("drag-over");
    });

    column.addEventListener("dragleave", () => {
      column.classList.remove("drag-over");
    });

    column.addEventListener("drop", async (event) => {
      event.preventDefault();

      column.classList.remove("drag-over");

      const card = document.querySelector(".pipeline-card.dragging");

      if (!card) return;

      const leadId = card.dataset.leadId;
      const newStatus = column.dataset.status;

      if (!leadId || !newStatus) return;

      const csrfToken = document.querySelector(
        'meta[name="csrf-token"]'
      )?.content;

      try {
        const response = await fetch(`/leads/${leadId}/update_status`, {
          method: "PATCH",
          headers: {
            "Content-Type": "application/json",
            "Accept": "application/json",
            "X-CSRF-Token": csrfToken
          },
          body: JSON.stringify({
            status: newStatus
          })
        });

        const data = await response.json();

        if (!response.ok || !data.success) {
          throw new Error(data.error || "Status update failed");
        }

        // Remove card from old column
        card.remove();

        // Add card to new column
        const leadsContainer = column.querySelector(".pipeline-leads");

        leadsContainer.appendChild(card);

        // Update select value
        const select = card.querySelector(".status-select");

        if (select) {
          select.value = newStatus;
        }

        // Remove "No leads" message
        const emptyMessage = leadsContainer.querySelector(".pipeline-empty");

        if (emptyMessage) {
          emptyMessage.remove();
        }

        updateColumnCounts();

        showPipelineMessage(
          `Lead moved to ${newStatus} successfully`
        );

      } catch (error) {
        console.error(error);

        showPipelineMessage(
          error.message || "Unable to update lead status",
          true
        );
      }
    });
  });


  function updateColumnCounts() {
    document.querySelectorAll(".pipeline-column").forEach((column) => {
      const count = column.querySelectorAll(".pipeline-card").length;

      const countElement =
        column.querySelector(".pipeline-column-header span");

      if (countElement) {
        countElement.textContent =
          `${count} lead${count === 1 ? "" : "s"}`;
      }
    });
  }


  function showPipelineMessage(message, error = false) {
    const oldMessage =
      document.querySelector(".pipeline-message");

    if (oldMessage) {
      oldMessage.remove();
    }

    const messageBox = document.createElement("div");

    messageBox.className =
      `pipeline-message ${error ? "error" : "success"}`;

    messageBox.textContent = message;

    document.body.appendChild(messageBox);

    setTimeout(() => {
      messageBox.remove();
    }, 2500);
  }
});