
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:init-fn 'app.main/main!) (:mode :native) (:reload-fn 'app.main/reload!) (:target :native)
      :modules $ [] |calcit-http/ |stir-template/
    :server $ {} (:init-fn 'app.main/demo-server!) (:mode :native) (:reload-fn 'app.main/reload!) (:target :native)
      :modules $ [] |calcit-http/ |stir-template/
  :files $ {} $ 'app.main
    %{} 'FileEntry
      :defs $ {}
        'ResponseValue $ %{} 'CodeEntry
          :code $ quote $ defunion ResponseValue Tag Number String (Map Tag String)
          :schema $ quote UnionDef
        'demo-server! $ %{} 'CodeEntry
          :code $ quote $ defn demo-server! ()
            serve-http!
              Some $ {} $ :port 4000
              fn (raw)
                fn-type $ Fn (Map Tag Dynamic)
                  -> $ Map Tag ResponseValue
                  :open :host
                match
                  on-request $ http.core/decode-request raw
                  (:some response) response
                  (:none)
                    ok-response |text/json $ format-cirru-edn raw
          :schema $ quote $ Fn (-> FfiTask) (:features :io)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! () (demo-server!)
          :schema $ quote $ Fn (-> FfiTask) (:features :io)
        'mid-call $ %{} 'CodeEntry
          :code $ quote $ defn mid-call () (println "|Calling internal function") &unit
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'ok-response $ %{} 'CodeEntry
          :code $ quote $ defn ok-response (content-type response-body)
            {} (:status :ok) (:code 200)
              :headers $ {} $ :content-type content-type
              :body response-body
          :schema $ quote $ Fn String String
            -> $ Map Tag ResponseValue
        'on-request $ %{} 'CodeEntry
          :code $ quote $ defn on-request (request)
            println "|Handling request:" (:method request) (:path request)
            match (:path request)
              |/html $ Some $ ok-response |text/html
                make-page $ {} (:title "|Calcit HTTP Demo")
                  :styles $ [] |https://cdn.tiye.me/favored-fonts/main-fonts.css
                  :content $ typed-node-to-legacy $ TypedHtmlElement :name :div :attrs ({}) :style
                    {} $ :font-family ui/font-normal
                    , :children
                      [] $ TypedHtmlElement :name :h1 :attrs ({}) :style
                        {} $ :color :red
                        , :children $ [] "|A demo page"
              |/json $ Some $ ok-response |application/json
                json-pretty $ {} (:message "|a piece of json") (:status false)
              |/post-json $ let
                  text $ .unwrap-or (:body request) |
                match
                  json:parse $ if (= text |) |null text
                  (:ok data)
                    Some $ ok-response |application/json $ json:pretty
                      JsonValue :object $ {}
                        |message $ JsonValue :string "|another piece of json"
                        |status $ JsonValue :bool false
                        |sent-data data
                  (:err _)
                    Some $ {} (:status :error) (:code 400)
                      :headers $ {} $ :content-type |application/json
                      :body $ json:pretty $ JsonValue :object
                        {} $ |error $ JsonValue :string "|Invalid JSON"
              _ None
          :schema $ quote $ Fn http.core/Request
            -> $ Option $ Map Tag ResponseValue
            :features :io
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (println |Reload) &unit
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          http.core :refer $ serve-http!
          stir-template.ui :as ui
          stir-template.core :refer $ TypedHtmlElement typed-node-to-legacy
          stir-template.alias :refer $ make-page
