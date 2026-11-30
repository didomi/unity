namespace IO.Didomi.SDK.Events
{
    /// <summary>
    /// A widget failed to load, show, or hide.
    /// </summary>
    public class WidgetErrorEvent : Event
    {
        private string widgetId;
        private string reason;

        public WidgetErrorEvent(
            string widgetId,
            string reason
        )
        {
            this.widgetId = widgetId;
            this.reason = reason;
        }

        /// <summary>
        /// Identifier of the widget, or null when unknown.
        /// </summary>
        public string getWidgetId()
        {
            return widgetId;
        }

        /// <summary>
        /// Reason for the widget failure.
        /// </summary>
        public string getReason()
        {
            return reason;
        }
    }
}
