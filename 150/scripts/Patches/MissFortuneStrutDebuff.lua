-- NOT RETAIL. MissFortuneStrutDebuff (1.0.0.132 script) with the gameplay globals of the client's own stub of this script: NonDispellable = true. The
-- buff stays BUFF_Internal, which no client is sent: the replays of 3.11 and 3.12 never show it added (MissFortuneStrut 264 times); the one
-- recording that starts while it is on lists it with type 0.
Patches = {
  { Global = "NonDispellable", Value = true, New = true },
}
