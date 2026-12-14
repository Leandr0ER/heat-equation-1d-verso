// Renders every Vega-Lite chart in the page. Each chart is a <div class="vega-lite">
// whose data-spec attribute holds the Vega-Lite specification as JSON.
(function () {
  document.querySelectorAll(".vega-lite[data-spec]:not([data-rendered])").forEach(function (el) {
    el.setAttribute("data-rendered", "");
    var spec = JSON.parse(el.getAttribute("data-spec"));
    // ast: true evaluates Vega expressions with an interpreter instead of new Function,
    // which Verso's Content Security Policy forbids.
    vegaEmbed(el, spec, { ast: true, actions: false }).catch(function (err) {
      el.textContent = "Could not render chart: " + err;
    });
  });
})();
