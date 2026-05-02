/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import { Layout } from "./components/Layout";
import { Toaster } from "sonner";

export default function App() {
  return (
    <>
      <Toaster position="top-center" richColors />
      <Layout />
    </>
  );
}

