/* YANA: Adresse nur nach bewusstem Klick serverseitig pruefen.
   Gemeinsame Nutzung fuer Neuanlage, Entwurfsbearbeitung und Aenderungsantrag. */
(() => {
    "use strict";
    const form = document.getElementById("new-facility-form")
        || document.getElementById("edit-facility-form")
        || document.getElementById("change-facility-form");
    if (!form) return;

    const button = form.querySelector("#geocode-button");
    const tokenInput = form.querySelector("#geocode_token");
    const feedback = form.querySelector("#geocode-feedback");
    const result = form.querySelector("#geocode-result");
    const formatted = form.querySelector("#geocode-formatted");
    const coordinates = form.querySelector("#geocode-coordinates");
    const mapLink = form.querySelector("#geocode-map-link");
    const endpoint = form.dataset.geocodeUrl || "/portal/hilfestellen/neu/standort-pruefen";
    if (!button || !tokenInput || !feedback || !result || !formatted || !coordinates || !mapLink) return;

    const related = ["category_id", "facility_type", "street", "housenumber", "postcode", "city", "non_confidential"];
    function resetConfirmation() {
        tokenInput.value = "";
        result.hidden = true;
        feedback.textContent = "Keine aktuelle Standortbestätigung. Bei geänderter Anschrift ohne neue Prüfung werden die bisherigen Koordinaten entfernt.";
        feedback.dataset.state = "neutral";
    }
    for (const id of related) {
        const field = form.querySelector(`[id="${id}"]`);
        if (field) {
            field.addEventListener("input", resetConfirmation);
            field.addEventListener("change", resetConfirmation);
        }
    }

    button.addEventListener("click", async () => {
        resetConfirmation();
        const required = ["category_id", "street", "housenumber", "postcode", "city"];
        for (const id of required) {
            const field = form.querySelector(`[id="${id}"]`);
            if (!field || !field.value.trim() || !field.reportValidity()) {
                if (field) field.focus();
                feedback.dataset.state = "error";
                feedback.textContent = "Bitte die vollständige Anschrift eintragen.";
                return;
            }
        }
        const categoryField = form.querySelector("#category_id");
        if (categoryField && categoryField.options[categoryField.selectedIndex]?.textContent.trim() === "Frauenhaus") {
            feedback.dataset.state = "error";
            feedback.textContent = "Für Frauenhäuser sind externe Standortermittlungen gesperrt.";
            return;
        }
        const typeField = form.querySelector("#facility_type");
        if (!typeField || !typeField.value.trim()) {
            feedback.dataset.state = "error";
            feedback.textContent = "Für die Standortermittlung ist eine freigegebene Einrichtungsart erforderlich. Die Hilfestelle kann ohne diesen Wert gespeichert werden.";
            return;
        }
        const checkbox = form.querySelector("#non_confidential");
        if (!checkbox || !checkbox.checked) {
            feedback.dataset.state = "error";
            feedback.textContent = "Bitte zuerst bestätigen, dass dies eine öffentlich bekannte, nicht vertrauliche Anschrift ist.";
            return;
        }
        const data = new FormData(form);
        button.disabled = true;
        feedback.dataset.state = "neutral";
        feedback.textContent = "Adresse wird geprüft …";
        try {
            const response = await fetch(endpoint, {
                method: "POST",
                credentials: "same-origin",
                body: data,
                cache: "no-store",
                headers: { "Accept": "application/json" },
            });
            const payload = await response.json();
            if (!response.ok) {
                throw new Error(typeof payload.detail === "string" ? payload.detail : "Adressprüfung fehlgeschlagen.");
            }
            tokenInput.value = payload.confirmation_token;
            formatted.textContent = payload.formatted;
            coordinates.textContent = `Breitengrad: ${payload.latitude} · Längengrad: ${payload.longitude}`;
            const lat = Number(payload.latitude);
            const lon = Number(payload.longitude);
            const osm = new URL("https://www.openstreetmap.org/");
            osm.searchParams.set("mlat", String(lat));
            osm.searchParams.set("mlon", String(lon));
            osm.hash = `map=17/${lat}/${lon}`;
            mapLink.href = osm.toString();
            result.hidden = false;
            feedback.dataset.state = "success";
            feedback.textContent = "Standort ermittelt. Bitte den Treffer prüfen und anschließend speichern.";
        } catch (error) {
            feedback.dataset.state = "error";
            feedback.textContent = error instanceof Error ? error.message : "Standortprüfung derzeit nicht möglich.";
        } finally {
            button.disabled = false;
        }
    });
})();
