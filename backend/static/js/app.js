const form = document.getElementById("analyze-form");
const documentsInput = document.getElementById("documents");
const submitButton = document.getElementById("submit-button");
const message = document.getElementById("message");
const output = document.getElementById("output");
let currentResults = [];
let currentSummary = {};


form.addEventListener("submit", async (event) => {
    event.preventDefault();

    resetInterface();

    const documents = documentsInput.files;

    if (!documents || documents.length === 0) {
        showError("Sélectionnez au moins un document DOCX.");
        return;
    }

    const invalidFiles = Array.from(documents).filter(
        (file) => !file.name.toLowerCase().endsWith(".docx")
    );

    if (invalidFiles.length > 0) {
        const fileNames = invalidFiles
            .map((file) => file.name)
            .join(", ");

        showError(
            `Seuls les fichiers DOCX sont autorisés : ${fileNames}`
        );

        return;
    }

    const formData = new FormData();

    for (const documentFile of documents) {
        formData.append("documents", documentFile);
    }

    setLoadingState(true);

    try {
        const response = await fetch("/api/analyze", {
            method: "POST",
            body: formData,
        });

        let payload;

        try {
            payload = await response.json();
        } catch {
            throw new Error(
                "Le serveur a retourné une réponse invalide."
            );
        }

        if (!response.ok) {
            throw new Error(
                payload.detail
                || "Une erreur est survenue pendant le traitement."
            );
        }

        renderSummary(payload.summary);
        renderResults(payload.results);

        showSuccess(
            `${payload.summary.processed} document(s) traité(s).`
        );

        output.style.display = "block";

    } catch (error) {
        showError(error.message);
    } finally {
        setLoadingState(false);
    }
});


function setLoadingState(isLoading) {
    submitButton.disabled = isLoading;

    submitButton.textContent = isLoading
        ? "Analyse en cours..."
        : "Analyser";
}


function resetInterface() {
    message.className = "message";
    message.textContent = "";
    message.style.display = "none";

    output.innerHTML = "";
    output.style.display = "none";
    currentResults = [];
    currentSummary = {};
}


function showError(errorText) {
    message.className = "message error";
    message.textContent = errorText;
    message.style.display = "block";
}


function showSuccess(successText) {
    message.className = "message success";
    message.textContent = successText;
    message.style.display = "block";
}


function renderSummary(summary = {}) {
    currentSummary = { ...summary };

    const processed = summary.processed ?? 0;
    const classified = summary.classified ?? 0;
    const matched = summary.matched ?? 0;
    const pendingValidation = summary.pending_validation ?? 0;
    const approved = summary.approved ?? 0;
    const rejected = summary.rejected ?? 0;

    output.innerHTML = `
        <h2>Résultats</h2>

        <div class="metrics">
            <div class="metric">
                <span>Documents traités</span>
                <strong>${escapeHtml(processed)}</strong>
            </div>

            <div class="metric">
                <span>Propositions IA</span>
                <strong>${escapeHtml(classified)}</strong>
            </div>

            <div class="metric">
                <span>Employés retrouvés</span>
                <strong>${escapeHtml(matched)}</strong>
            </div>

            <div class="metric">
                <span>En attente de validation RH</span>
                <strong>${escapeHtml(pendingValidation)}</strong>
            </div>

            <div class="metric">
                <span>Approuvés</span>
                <strong>${escapeHtml(approved)}</strong>
            </div>

            <div class="metric">
                <span>Refusés</span>
                <strong>${escapeHtml(rejected)}</strong>
            </div>
        </div>

        <div id="results-container"></div>
    `;
}


function renderResults(results = []) {
    currentResults = results;

    const resultsContainer =
        document.getElementById("results-container");

    if (!resultsContainer) {
        return;
    }

    if (!results.length) {
        resultsContainer.innerHTML = `
            <p class="empty-value">
                Aucun résultat disponible.
            </p>
        `;

        return;
    }

    resultsContainer.innerHTML = currentResults
        .map((item, index) => renderResult(item, index))
        .join("");
}


function renderResult(item = {}, resultIndex = 0) {
    const classification = item.classification || {};
    const extraction = item.extracted_fields || {};
    const matching = item.matching || {};
    const fields = extraction.fields || {};

    const statusInfo = getStatusInfo(item.status);

    return `
        <article class="result">
            <div class="result-header">
                <h2>
                    ${escapeHtml(item.file_name || "Document")}
                </h2>

                <span class="badge ${statusInfo.className}">
                    ${escapeHtml(statusInfo.label)}
                </span>
            </div>

            <div class="metrics">
                <div class="metric">
                    <span>Type proposé par l'IA</span>
                    <strong>
                        ${escapeHtml(
                            classification.document_type
                            || "unknown"
                        )}
                    </strong>
                </div>

                <div class="metric">
                    <span>Confiance classification</span>
                    <strong>
                        ${formatPercentage(
                            classification.confidence
                        )}
                    </strong>
                </div>

                <div class="metric">
                    <span>Complétude</span>
                    <strong>
                        ${formatPercentage(
                            extraction.completeness_score
                        )}
                    </strong>
                </div>

                <div class="metric">
                    <span>Employé trouvé</span>
                    <strong>
                        ${matching.matched ? "Oui" : "Non"}
                    </strong>
                </div>
            </div>

            <h3>Champs extraits</h3>

            <table>
                <tbody>
                    ${renderFields(fields)}
                </tbody>
            </table>

            <h3>Employé associé</h3>

            <table>
                <tbody>
                    <tr>
                        <th>Méthode</th>
                        <td>
                            ${renderValue(matching.method)}
                        </td>
                    </tr>

                    <tr>
                        <th>Confiance</th>
                        <td>
                            ${formatPercentage(
                                matching.confidence
                            )}
                        </td>
                    </tr>

                    <tr>
                        <th>Matricule</th>
                        <td>
                            ${renderValue(
                                matching.employee_matricule
                            )}
                        </td>
                    </tr>

                    <tr>
                        <th>Nom</th>
                        <td>
                            ${renderValue(
                                matching.employee_name
                            )}
                        </td>
                    </tr>
                </tbody>
            </table>

            <details>
                <summary>Voir le texte extrait</summary>

                <pre>${
                    escapeHtml(
                        item.text_preview
                        || "Aucun texte disponible."
                    )
                }</pre>
            </details>

            <details>
                <summary>Voir le JSON complet</summary>

                <pre>${
                    escapeHtml(
                        JSON.stringify(item, null, 2)
                    )
                }</pre>
            </details>

            ${
                item.status === "pending_validation"
                    ? `
                        <div class="review-actions">
                            <p>
                                Vérifiez la proposition avant de prendre
                                votre décision finale.
                            </p>
                            <div>
                                <button
                                    class="review-button reject"
                                    type="button"
                                    onclick="reviewResult(
                                        ${resultIndex},
                                        'rejected'
                                    )"
                                >
                                    Refuser
                                </button>
                                <button
                                    class="review-button approve"
                                    type="button"
                                    onclick="reviewResult(
                                        ${resultIndex},
                                        'approved'
                                    )"
                                >
                                    Approuver
                                </button>
                            </div>
                        </div>
                    `
                    : ""
            }
        </article>
    `;
}


function reviewResult(resultIndex, decision) {
    const result = currentResults[resultIndex];

    if (
        !result
        || result.status !== "pending_validation"
        || !["approved", "rejected"].includes(decision)
    ) {
        return;
    }

    result.status = decision;
    currentSummary.pending_validation = Math.max(
        0,
        (currentSummary.pending_validation ?? 0) - 1
    );
    currentSummary.approved =
        (currentSummary.approved ?? 0)
        + (decision === "approved" ? 1 : 0);
    currentSummary.rejected =
        (currentSummary.rejected ?? 0)
        + (decision === "rejected" ? 1 : 0);

    renderSummary(currentSummary);
    renderResults(currentResults);
}


function renderFields(fields = {}) {
    const entries = Object.entries(fields);

    if (!entries.length) {
        return `
            <tr>
                <td colspan="2" class="empty-value">
                    Aucun champ extrait.
                </td>
            </tr>
        `;
    }

    return entries
        .map(([fieldName, fieldData]) => {
            let value = fieldData;

            if (
                fieldData
                && typeof fieldData === "object"
                && Object.prototype.hasOwnProperty.call(
                    fieldData,
                    "value"
                )
            ) {
                value = fieldData.value;
            }

            return `
                <tr>
                    <th>
                        ${escapeHtml(formatFieldName(fieldName))}
                    </th>

                    <td>
                        ${renderValue(value)}
                    </td>
                </tr>
            `;
        })
        .join("");
}


function renderValue(value) {
    if (
        value === null
        || value === undefined
        || value === ""
    ) {
        return `
            <span class="empty-value">
                Non renseigné
            </span>
        `;
    }

    if (Array.isArray(value)) {
        return escapeHtml(value.join(", "));
    }

    if (typeof value === "object") {
        return escapeHtml(
            JSON.stringify(value)
        );
    }

    return escapeHtml(value);
}


function formatPercentage(value) {
    const numericValue = Number(value);

    if (Number.isNaN(numericValue)) {
        return "0 %";
    }

    return `${Math.round(numericValue * 100)} %`;
}


function formatFieldName(fieldName) {
    return String(fieldName)
        .replaceAll("_", " ")
        .replace(/\b\w/g, (letter) => letter.toUpperCase());
}


function getStatusInfo(status) {
    if (status === "approved") {
        return {
            label: "Approuvé",
            className: "ok",
        };
    }

    if (status === "pending_validation") {
        return {
            label: "En attente de validation RH",
            className: "pending",
        };
    }

    if (status === "rejected") {
        return {
            label: "Refusé",
            className: "error",
        };
    }

    return {
        label: status || "Statut inconnu",
        className: "pending",
    };
}


function escapeHtml(value) {
    return String(value ?? "")
        .replaceAll("&", "&amp;")
        .replaceAll("<", "&lt;")
        .replaceAll(">", "&gt;")
        .replaceAll('"', "&quot;")
        .replaceAll("'", "&#039;");
}
